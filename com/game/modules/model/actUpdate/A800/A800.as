package com.game.modules.model.actUpdate.A800
{
   import com.game.global.GlobalConfig;
   import com.game.locators.GameData;
   import com.game.modules.vo.NewsVo;
   import flash.utils.ByteArray;
   import flash.utils.Timer;
   import org.green.server.core.GreenSocket;
   import org.green.server.events.MsgEvent;
   import org.green.server.manager.SocketManager;
   
   public class A800
   {
      
      private static var _ins:A800;
      
      private static var actConfig:Object = {
         798:{
            "actId":798,
            "actTime":[20260320000000,20260428235959],
            "actName":"五行镜启镇伏魔息",
            "url":"assets/activity/zrk2026/Act798/Act798Entrance.swf",
            "msg":"您在“五行镜启镇伏魔息”活动中的扫荡已完成，记得及时领取！"
         },
         806:{
            "actId":806,
            "actTime":[20260413000000,20260514235959],
            "actName":"寒渊封劫・冰螭现世",
            "url":"assets/activity/djj2026/Act806/Act806Entrance.swf",
            "msg":"您在“寒渊封劫・冰螭现世”活动中的扫荡已完成，记得及时领取！"
         },
         809:{
            "actId":809,
            "actTime":[20260428000000,20260611235959],
            "actName":"冰龙神超进化·凛渊试锋",
            "url":"assets/activity/zkz26/Act809/Act809Entrance.swf",
            "msg":"您在“冰龙神超进化·凛渊试锋”活动中的扫荡已完成，记得及时领取！"
         }
      };
      
      private var _con:GreenSocket;
      
      private var _gopTime:Timer;
      
      private var _actMsgDic:Object;
      
      public function A800()
      {
         super();
         this._gopTime = new Timer(10000,1);
      }
      
      public static function get ins() : A800
      {
         return _ins = _ins || new A800();
      }
      
      protected function get con() : GreenSocket
      {
         if(this._con == null)
         {
            this._con = SocketManager.getGreenSocket();
         }
         return this._con;
      }
      
      public function onAct800Update(evt:MsgEvent) : void
      {
         var endTime:Number = NaN;
         var count:int = 0;
         var i:int = 0;
         if(evt == null)
         {
            return;
         }
         evt.msg.body.position = 0;
         var oper:String = evt.msg.body.readUTF();
         var params:Object = {};
         var actId:int = 0;
         var flag:int = 0;
         switch(oper)
         {
            case "all_info":
               this._actMsgDic = {};
               count = evt.msg.body.readInt();
               for(i = 0; i < count; i++)
               {
                  actId = evt.msg.body.readInt();
                  flag = evt.msg.body.readInt();
                  this._actMsgDic[actId + "_" + flag] = {
                     "actId":actId,
                     "flag":flag,
                     "status":evt.msg.body.readInt(),
                     "endTime":evt.msg.body.readInt(),
                     "arg":evt.msg.body.readInt()
                  };
                  this.checkActMsg();
               }
               break;
            case "notice":
               this.decodeNotice(evt.msg.body);
               break;
            case "click":
               this.decodeClick(evt.msg.body);
               break;
            case "del":
               this.decodeDel(evt.msg.body);
         }
      }
      
      private function decodeClick(body:ByteArray) : void
      {
         var msgName:String = null;
         var boxVipMessages:Array = null;
         var vo:NewsVo = null;
         var i:int = 0;
         var params:Object = {};
         params["result"] = body.readInt();
         if(params["result"] == 0)
         {
            params["actId"] = body.readInt();
            params["actFlag"] = body.readInt();
            params["is_del"] = body.readInt();
            msgName = "A" + params["actId"] + "_" + params["actFlag"] + "Message";
            if(Boolean(params["is_del"]))
            {
               delete GlobalConfig.otherObj[msgName];
            }
            boxVipMessages = GameData.instance.boxVipMessages;
            for(i = 0; i < boxVipMessages.length; i++)
            {
               vo = boxVipMessages[i];
               if(!(!vo || vo.type != 5 || vo.alertType != 3 || !vo.data))
               {
                  if(vo.data.actId == params["actId"])
                  {
                     GameData.instance.boxVipMessages.splice(i,1);
                     break;
                  }
               }
            }
            GameData.instance.showMessagesCome();
         }
      }
      
      private function decodeDel(body:ByteArray) : void
      {
         var vo:NewsVo = null;
         var actId:int = body.readInt();
         var actFlag:int = body.readInt();
         var msgName:String = "A" + actId + "_" + actFlag + "Message";
         delete GlobalConfig.otherObj[msgName];
         var boxVipMessages:Array = GameData.instance.boxVipMessages;
         for(var i:int = 0; i < boxVipMessages.length; i++)
         {
            vo = boxVipMessages[i];
            if(!(!vo || vo.type != 5 || vo.alertType != 3 || !vo.data))
            {
               if(vo.data.actId == actId)
               {
                  GameData.instance.boxVipMessages.splice(i,1);
                  break;
               }
            }
         }
         GameData.instance.showMessagesCome();
      }
      
      private function decodeNotice(body:ByteArray) : void
      {
         var params:Object = {};
         params["actId"] = body.readInt();
         params["flag"] = body.readInt();
         params["status"] = body.readInt();
         params["endTime"] = body.readInt();
         params["arg"] = body.readInt();
         if(!this._actMsgDic)
         {
            this._actMsgDic = {};
         }
         this._actMsgDic[params["actId"] + "_" + params["flag"]] = {
            "actId":params["actId"],
            "flag":params["flag"],
            "status":params["status"],
            "endTime":params["endTime"],
            "arg":params["arg"]
         };
         this.checkActMsg();
      }
      
      private function checkActMsg() : void
      {
         var actData:Object = null;
         var configData:Object = null;
         var keyStr:String = null;
         var msgName:String = null;
         var vo:NewsVo = null;
         var endTime:Number = 0;
         var actId:int = 0;
         var actFlag:int = 0;
         for(keyStr in this._actMsgDic)
         {
            actData = this._actMsgDic[keyStr];
            if(actData)
            {
               actId = int(int(actData["actId"]) || 0);
               actFlag = int(int(actData["flag"]) || 0);
               if(actId)
               {
                  configData = actConfig[actId];
                  if(configData)
                  {
                     endTime = Number(actData["endTime"]);
                     msgName = "A" + actId + "_" + actFlag + "Message";
                     vo = new NewsVo();
                     vo.alertType = 3;
                     vo.type = 5;
                     vo.data["otherKey"] = msgName;
                     vo.data["actId"] = actId;
                     vo.data["actFlag"] = actFlag;
                     vo.data["actTime"] = configData["actTime"];
                     vo.data["actName"] = configData["actName"];
                     vo.data["url"] = configData["url"];
                     vo.msg = configData["msg"];
                     GameData.instance.boxVipMessages.push(vo);
                     GameData.instance.showMessagesCome();
                  }
               }
            }
         }
      }
   }
}

