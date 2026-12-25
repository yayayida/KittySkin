#import <Foundation/Foundation.h>
#import <spawn.h>
#import <sys/wait.h>
#import <poll.h>
#import <signal.h>
#import <fcntl.h>
#import <unistd.h>
#import <errno.h>
#import <libproc.h>
extern char **environ;
static NSString *const app=@"/Applications/ChatGPT.app";
static NSString *const ident=@"identifier \"com.openai.codex\" and anchor apple generic and certificate leaf[subject.OU] = \"2DC432GLL2\"";
static int run(NSString *file,NSArray *args) {
    NSTask *t=[NSTask new]; t.executableURL=[NSURL fileURLWithPath:file];t.arguments=args;
    t.standardInput=t.standardOutput=t.standardError=[NSFileHandle fileHandleWithNullDevice];
    if(![t launchAndReturnError:nil])return -1;
    [t waitUntilExit];return t.terminationStatus;
}
static void notice(NSString *message){
    NSString *s=[NSString stringWithFormat:@"display dialog \"%@\" with title \"🎀 KittySkin\" buttons {\"知道了\"} default button 1",message];
    run(@"/usr/bin/osascript",@[@"-e",s]);
}
static BOOL verified(void){
    return run(@"/usr/bin/codesign",@[@"--verify", [@"-R=" stringByAppendingString:ident],app])==0;
}
static int running(void){
    int bytes=proc_listpids(PROC_UID_ONLY,getuid(),NULL,0);
    if(bytes<=0)return -1;
    int capacity=bytes+4096;
    NSMutableData *buffer=[NSMutableData dataWithLength:capacity];
    pid_t *ids=buffer.mutableBytes;
    int used=proc_listpids(PROC_UID_ONLY,getuid(),ids,capacity);
    if(used<=0||used>=capacity)return -1;
    char path[PROC_PIDPATHINFO_MAXSIZE];
    for(int i=0;i<used/(int)sizeof(pid_t);i++){
        if(ids[i]>0 && proc_pidpath(ids[i],path,sizeof path)>0 &&
           !strcmp(path,"/Applications/ChatGPT.app/Contents/MacOS/ChatGPT"))return 0;
    }
    return 1;
}
static NSString *payload(NSString *css) {
    NSData *data=[NSJSONSerialization dataWithJSONObject:@[css] options:0 error:nil];
    NSString *quoted=[[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding];
    return [NSString stringWithFormat:
       @"(()=>{if(window!==window.top||location.protocol!=='app:'||location.host!=='-'||location.pathname!=='/index.html'||(new URLSearchParams(location.search).get('initialRoute')||'').startsWith('/avatar-overlay'))return false;"
        "if(document.__kittySkinV2)return true;"
        "const style=new CSSStyleSheet();style.replaceSync(%@[0]);"
        "document.adoptedStyleSheets=[...document.adoptedStyleSheets,style];"
        "Object.defineProperty(document,'__kittySkinV2',{value:true});return true;})()",quoted];
}
// Local UI only.
static BOOL eligible(NSDictionary *t){
    if(![t[@"type"] isEqual:@"page"]||![t[@"url"] isKindOfClass:NSString.class])return NO;
    NSString *url=t[@"url"];
    return [url isEqual:@"app://-/index.html"]||[url hasPrefix:@"app://-/index.html?"]||[url hasPrefix:@"app://-/index.html#"];
}
static int outfd=-1;
static long seq;
static NSMutableDictionary *pending,*windows;
static NSString *source;
static BOOL applied;
static void sendCommand(NSString *name,NSDictionary *args,NSString *session,NSString *target){
    NSNumber *key=@(++seq);
    NSMutableDictionary *packet=[@{@"id":key,@"method":name,@"params":args} mutableCopy];
    if(session)packet[@"sessionId"]=session;
    if(target)pending[key]=@[name,target];
    NSMutableData *bytes=[[NSJSONSerialization dataWithJSONObject:packet options:0 error:nil] mutableCopy];
    [bytes increaseLengthBy:1];
    const char *p=bytes.bytes;
    for(NSUInteger n=bytes.length;n;){
        ssize_t sent=write(outfd,p,n);
        if(sent<0&&errno==EINTR)continue;
        if(sent<=0)break;
        n-=sent;p+=sent;
    }
}
static void receiveMessage(NSData *data){
    NSDictionary *m=[NSJSONSerialization JSONObjectWithData:data options:0 error:nil];
    if(![m isKindOfClass:NSDictionary.class])return;
    NSString *method=m[@"method"]; NSDictionary *args=m[@"params"];
    if([method isEqual:@"Target.targetCreated"]||[method isEqual:@"Target.targetInfoChanged"]){
        NSDictionary *t=args[@"targetInfo"]; NSString *key=t[@"targetId"];
        if(key && eligible(t)&& !windows[key]){
            windows[key]=@"";
            sendCommand(@"Target.attachToTarget",@{@"targetId":key,@"flatten":@YES},nil,key);
        }
    }else if([method isEqual:@"Target.targetDestroyed"]&&args[@"targetId"]){
        [windows removeObjectForKey:args[@"targetId"]];
    }else if([method isEqual:@"Target.detachedFromTarget"]&&args[@"sessionId"]){
        [windows removeObjectsForKeys:[windows allKeysForObject:args[@"sessionId"]]];
    }else if(m[@"id"]){
        NSArray *item=pending[m[@"id"]];if(!item)return;
        [pending removeObjectForKey:m[@"id"]];
        NSString *key=item[1];if(!windows[key])return;
        if([item[0] isEqual:@"Target.attachToTarget"]){
            NSString *sid=m[@"result"][@"sessionId"];
            if(!sid){[windows removeObjectForKey:key];return;}
            windows[key]=sid;
            sendCommand(@"Page.addScriptToEvaluateOnNewDocument",@{@"source":source,@"worldName":@"KittySkinStyle"},sid,nil);
            sendCommand(@"Runtime.evaluate",@{@"expression":source,@"returnByValue":@YES},sid,key);
        }else if([item[0] isEqual:@"Runtime.evaluate"]&&[m[@"result"][@"result"][@"value"] isEqual:@YES])applied=YES;
    }
}
static void listenForWindows(int fd,pid_t pid){
    pending=[NSMutableDictionary new]; windows=[NSMutableDictionary new];
    sendCommand(@"Target.setDiscoverTargets",@{@"discover":@YES,@"filter":@[@{@"type":@"page"}]},nil,nil);
    unsigned char buffer[8192]; NSMutableData *message=[NSMutableData data];
    BOOL warned=NO,skip=NO;
    NSTimeInterval deadline=NSProcessInfo.processInfo.systemUptime+40;
    for(;;)@autoreleasepool{
        int timeout=-1;
        if(!applied&&!warned)timeout=MAX(0,(int)((deadline-NSProcessInfo.processInfo.systemUptime)*1000));
        struct pollfd f={fd,POLLIN,0};int ready=poll(&f,1,timeout);
        if(ready<0&&errno==EINTR)continue;
        if(!ready){
            warned=YES;
            if(kill(pid,0)==0)notice(@"若主题未生效，请保存草稿，按 ⌘Q 退出后打开原版。");
            continue;
        }
        if(ready<0)break;
        ssize_t n=read(fd,buffer,sizeof buffer);
        if(n<0&&errno==EINTR)continue;
        if(n<=0)break;
        for(ssize_t first=0;first<n;){
            unsigned char *end=memchr(buffer+first,0,n-first);
            ssize_t size=end?end-(buffer+first):n-first;
            if(message.length+size>1024*1024)skip=YES;
            if(!skip)[message appendBytes:buffer+first length:size];
            first+=size+1;
            if(end){
                if(!skip && message.length)receiveMessage(message);
                [message setLength:0];skip=NO;
            }
        }
    }
}
static pid_t launch(int *readFD){
    int toApp[2],fromApp[2];if(pipe(toApp)||pipe(fromApp))return -1;
    int input=fcntl(toApp[0],F_DUPFD_CLOEXEC,10),output=fcntl(fromApp[1],F_DUPFD_CLOEXEC,10);
    if(input<0||output<0)return -1;
    close(toApp[0]); close(fromApp[1]);
    posix_spawn_file_actions_t actions;posix_spawn_file_actions_init(&actions);
    posix_spawnattr_t attr;posix_spawnattr_init(&attr);
    posix_spawnattr_setflags(&attr,POSIX_SPAWN_CLOEXEC_DEFAULT);
    for(int i=0;i<3;i++)posix_spawn_file_actions_addopen(&actions,i,"/dev/null",i?O_WRONLY:O_RDONLY,0);
    posix_spawn_file_actions_adddup2(&actions,input,3);
    posix_spawn_file_actions_adddup2(&actions,output,4);
    char *args[]={"/Applications/ChatGPT.app/Contents/MacOS/ChatGPT","--remote-debugging-pipe",NULL};
    pid_t child=-1;int err=posix_spawn(&child,args[0],&actions,&attr,args,environ);
    posix_spawn_file_actions_destroy(&actions);posix_spawnattr_destroy(&attr);
    close(input);close(output);
    *readFD=fromApp[0];outfd=toApp[1];
    return err?-1:child;
}
static NSString *selection(NSString *dir, BOOL isOpen) {
    NSTask *panel=[NSTask new];NSPipe *reply=[NSPipe pipe];
    panel.executableURL=[NSURL fileURLWithPath:[dir.stringByDeletingLastPathComponent stringByAppendingPathComponent:@"Helpers/PalettePicker"]];
    panel.arguments=@[dir,isOpen?@"open":@"closed"];panel.standardOutput=reply;
    if(![panel launchAndReturnError:nil])return nil;
    [panel waitUntilExit];if(panel.terminationStatus)return nil;
    return [[NSString alloc]initWithData:[reply.fileHandleForReading readDataToEndOfFile] encoding:NSUTF8StringEncoding];
}

#import "Theme.m"
typedef enum { Check, Configure, Focus, Start } Action;
static Action actionFor(NSString *mode,BOOL open){
    if([mode isEqual:@"--check"])return Check;
    if([mode isEqual:@"--settings"])return Configure;
    return open?Focus:Start;
}
static NSDictionary *lastPalette(NSDictionary *catalog,NSUserDefaults *prefs){
    NSUInteger index;
    NSArray *profiles=readProfiles(catalog,prefs,&index);
    return index<profiles.count?profiles[index]:nil;
}
#ifndef KITTYSKIN_TEST
int main(int argc,char **argv){@autoreleasepool{
    if(argc!=2)return 2;
    NSString *mode=[NSString stringWithUTF8String:argv[1]];
    char path[PROC_PIDPATHINFO_MAXSIZE];
    if(proc_pidpath(getpid(),path,sizeof path)<=0)return 1;
    NSString *helper=[NSString stringWithUTF8String:path];
    NSString *dir=[helper.stringByDeletingLastPathComponent.stringByDeletingLastPathComponent stringByAppendingPathComponent:@"Resources"];
    NSDictionary *catalog=loadCatalog(dir);
    BOOL valid=catalog && verified();
    int status=running();
    Action action=actionFor(mode,status==0);
    if(action==Check){
        NSDictionary *pair=valid?lastPalette(catalog,preferences()):nil;
        printf("verified=%d running=%d presets=%lu selected=%ld\n",valid,status==0,(unsigned long)[catalog[@"themes"] count],(long)[pair[@"light"][Theme] integerValue]);
        return valid&&status>=0&&makeCSS(dir,catalog,pair)?0:1;
    }
    if(!valid){notice(@"请检查 ChatGPT.app 的位置、签名和 KittySkin 资源。");return 1;}
    if(status<0){notice(@"无法确认 ChatGPT 是否已退出，本次未启动。");return 1;}
    if(action==Focus)return run(@"/usr/bin/open",@[app]);
    NSDictionary *palettes=nil;
    if(action==Configure){
        NSString *pair=selection(dir,status==0);
        if(!pair){notice(@"设置面板未能打开。");return 1;}
        if(status==0||!pair.length)return 0;
        palettes=[NSJSONSerialization JSONObjectWithData:[pair dataUsingEncoding:NSUTF8StringEncoding] options:0 error:nil];
    }else{
        palettes=lastPalette(catalog,preferences());
    }
    NSString *css=makeCSS(dir,catalog,palettes);
    if(!css){notice(@"无法载入主题，请重新安装 KittySkin。");return 1;}
    status=running();
    if(status==0)return run(@"/usr/bin/open",@[app]);
    if(status<0)return 1;
    source=payload(css);
    int fd=-1;pid_t pid=launch(&fd);
    if(pid<1){notice(@"启动失败，请从「应用程序」正常打开 ChatGPT。");return 1;}
    signal(SIGPIPE,SIG_IGN);
    listenForWindows(fd,pid);
    int code=0;
    if(!applied && waitpid(pid,&code,WNOHANG)==0)notice(@"主题连接失败，请保存草稿后重启原版。");
    while(waitpid(pid,&code,0)<0 && errno==EINTR){}
    return 0;
}}
#endif
