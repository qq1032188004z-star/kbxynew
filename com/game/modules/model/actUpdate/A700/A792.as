package com.game.modules.model.actUpdate.A700
{
   import com.game.global.GlobalConfig;
   import com.game.locators.GameData;
   import com.game.locators.MsgDoc;
   import com.game.modules.vo.NewsVo;
   import flash.utils.Timer;
   import org.green.server.core.GreenSocket;
   import org.green.server.events.MsgEvent;
   import org.green.server.manager.SocketManager;
   
   public class A792
   {
      
      private static var _ins:A792;
      
      private var _con:GreenSocket;
      
      private var _gopTime:Timer;
      
      public function A792()
      {
         super();
         this._gopTime = new Timer(10000,1);
      }
      
      public static function get ins() : A792
      {
         return _ins = _ins || new A792();
      }
      
      protected function get con() : GreenSocket
      {
         if(this._con == null)
         {
            this._con = SocketManager.getGreenSocket();
         }
         return this._con;
      }
      
      public function onTimer() : void
      {
         var i:int = 0;
         var vo:NewsVo = null;
         if(!GlobalConfig.otherObj.hasOwnProperty("A792Sweep"))
         {
            if(!this._gopTime.running)
            {
               this.con.sendCmd(MsgDoc.OP_CLIENT_ACTIVITY_QINGYANG_NEW.send,792,["sweep_check"]);
               this._gopTime.start();
            }
         }
         else
         {
            i = int(GlobalConfig.otherObj["A792Sweep"]);
            if(i != 0)
            {
               if(!GlobalConfig.otherObj.hasOwnProperty("A792Message") && i <= GameData.instance.playerData.systemTimes)
               {
                  GlobalConfig.otherObj["A792Message"] = true;
                  vo = new NewsVo();
                  vo.alertType = 3;
                  vo.type = 5;
                  vo.data["otherKey"] = "A792Message";
                  vo.data["actId"] = 792;
                  vo.data["actTime"] = [20260306000000,20260428235959];
                  vo.data["actName"] = "五行镜启幻境突破";
                  vo.data["url"] = "assets/activity/djj2026/Act792/Act792Entrance.swf";
                  vo.msg = "您在“五行镜启幻境突破”活动中的扫荡已完成，记得及时领取！";
                  GameData.instance.boxVipMessages.push(vo);
                  GameData.instance.showMessagesCome();
               }
            }
         }
      }
      
      public function onAct792Update(evt:MsgEvent) : void
      {
         var endTime:Number = NaN;
         if(evt == null)
         {
            return;
         }
         evt.msg.body.position = 0;
         var oper:String = evt.msg.body.readUTF();
         var params:Object = {};
         switch(oper)
         {
            case "sweep_check":
               GlobalConfig.otherObj["A792Sweep"] = evt.msg.body.readInt();
         }
      }
   }
}

