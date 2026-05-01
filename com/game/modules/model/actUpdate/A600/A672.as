package com.game.modules.model.actUpdate.A600
{
   import com.game.modules.view.FaceView;
   import org.green.server.events.MsgEvent;
   
   public class A672
   {
      
      private static var _ins:A672;
      
      private var _act672Obj:Object = {};
      
      public function A672()
      {
         super();
      }
      
      public static function get ins() : A672
      {
         return _ins = _ins || new A672();
      }
      
      public function onAct672Update(evt:MsgEvent) : void
      {
         if(evt == null)
         {
            return;
         }
         evt.msg.body.position = 0;
         var oper:String = evt.msg.body.readUTF();
         var params:Object = new Object();
         switch(oper)
         {
            case "info":
               params["callCnt"] = evt.msg.body.readInt();
               params["escortCnt"] = evt.msg.body.readInt();
               params["successCnt"] = evt.msg.body.readInt();
               params["medal"] = evt.msg.body.readInt();
               params["tip"] = evt.msg.body.readInt();
               params["battleNum"] = evt.msg.body.readInt();
               params["zyNum"] = evt.msg.body.readInt();
               params["canGetBattleNum"] = evt.msg.body.readInt();
               this._act672Obj.zyTip = (params["tip"] & Math.pow(2,2)) == 0 ? 0 : 1;
               if(this._act672Obj.zyTip == 1)
               {
                  FaceView.clip.topClip.showRedPointByName("escortGoodsBtn",false);
               }
               break;
            case "new_assistant":
               FaceView.clip.topClip.showRedPointByName("escortGoodsBtn",true);
               break;
            case "tip":
               params["tip"] = evt.msg.body.readInt();
               this._act672Obj.zyTip = (params["tip"] & Math.pow(2,2)) == 0 ? 0 : 1;
               if(this._act672Obj.zyTip == 1)
               {
                  FaceView.clip.topClip.showRedPointByName("escortGoodsBtn",false);
               }
               break;
            case "assist_combat":
               params["result"] = evt.msg.body.readInt();
               params["zyNum"] = evt.msg.body.readInt();
               if(params["result"] == 0)
               {
                  FaceView.clip.topClip.showRedPointByName("escortGoodsBtn",false);
               }
         }
      }
   }
}

