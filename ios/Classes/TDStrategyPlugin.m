#import "TDStrategyPlugin.h"
#import <TDStrategy/TDStrategy.h>


@interface StrategyDelegateObject : NSObject<TDStrategyTriggerDelegate>
+ (void)setEventSink:(FlutterEventSink)eventSink;
@end

@implementation StrategyDelegateObject
static FlutterEventSink sEventSink = nil;

+ (void)setEventSink:(FlutterEventSink)eventSink {
    sEventSink = [eventSink copy];
}

- (void)tdStrategyDidTrigger:(TDStrategyResult *)result {
    NSMutableDictionary *dict = [[NSMutableDictionary alloc]init];
    dict[@"appId"]= result.appId;
    dict[@"taskId"] = result.taskId;
    dict[@"channelMsgType"] = result.channelMsgType;
    dict[@"pushId"] = result.pushId;
    dict[@"content"] = result.content;
    dict[@"userParams"] = result.userParams;
    dict[@"opsProperties"] = result.opsProperties;
    dispatch_async(dispatch_get_main_queue(), ^{
        if(sEventSink){
            sEventSink(dict);
        }
    });
}

@end


@implementation TDStrategyPlugin
+ (void)registerWithRegistrar:(NSObject<FlutterPluginRegistrar>*)registrar {
  FlutterMethodChannel* channel = [FlutterMethodChannel
      methodChannelWithName:@"thinkingdata.cn/Strategy"
            binaryMessenger:[registrar messenger]];
  TDStrategyPlugin* instance = [[TDStrategyPlugin alloc] init];
  [registrar addMethodCallDelegate:instance channel:channel];
    FlutterEventChannel* eventChannel = [FlutterEventChannel eventChannelWithName:@"thinkingdata.cn/Strategy/event" binaryMessenger:[registrar messenger]];
    [eventChannel setStreamHandler:instance];
}

- (void)handleMethodCall:(FlutterMethodCall*)call result:(FlutterResult)result {
  if ([@"enableLog" isEqualToString:call.method]) {
      bool enableLog = call.arguments;
      [TDStrategy enableLog:enableLog];
      result(nil);
  }else if([@"initWithConfig" isEqualToString:call.method]){
      TDStrategySettings *settings = [[TDStrategySettings alloc]init];
      settings.appId = call.arguments[@"appId"];
      settings.serverUrl = call.arguments[@"serverUrl"];
      NSNumber *modeNumber = call.arguments[@"mode"];
      if(modeNumber && modeNumber.intValue == 1){
          settings.mode = TDStrategyModeDebug;
      }
      [TDStrategy startWithSettings:settings];
      result(nil);
  }else if([@"fetch" isEqualToString:call.method]){
      [TDStrategy fetch];
      result(nil);
  }else if([@"setTriggerListener" isEqualToString:call.method]){
      [TDStrategy setTriggerDelegate:[[StrategyDelegateObject alloc]init]];
      result(nil);
  }else {
    result(FlutterMethodNotImplemented);
  }
}

- (FlutterError* _Nullable)onListenWithArguments:(id _Nullable)arguments eventSink:(FlutterEventSink)events {
    [StrategyDelegateObject setEventSink:events];
    return nil;
}

- (FlutterError* _Nullable)onCancelWithArguments:(id _Nullable)arguments {
    [StrategyDelegateObject setEventSink:nil];
    return nil;
}


@end
