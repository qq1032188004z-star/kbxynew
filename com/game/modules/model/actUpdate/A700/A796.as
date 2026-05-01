package com.game.modules.model.actUpdate.A700
{
   import com.game.modules.view.FaceView;
   import org.green.server.events.MsgEvent;
   
   public class A796
   {
      
      private static var _ins:A796;
      
      public function A796()
      {
         super();
      }
      
      public static function get ins() : A796
      {
         return _ins = _ins || new A796();
      }
      
      public function onAct796Update(evt:MsgEvent) : void
      {
         var len:int = 0;
         var hasBonus:Boolean = false;
         var i:int = 0;
         var obj:Object = null;
         if(evt == null)
         {
            return;
         }
         evt.msg.body.position = 0;
         var oper:String = evt.msg.body.readUTF();
         switch(oper)
         {
            case "open_ui":
               len = evt.msg.body.readInt();
               hasBonus = false;
               for(i = 0; i < len; i++)
               {
                  obj = {};
                  obj["index"] = evt.msg.body.readInt();
                  obj["id"] = evt.msg.body.readInt();
                  obj["num"] = evt.msg.body.readInt();
                  obj["price"] = evt.msg.body.readInt();
                  obj["has"] = evt.msg.body.readInt();
                  obj["isBuy"] = evt.msg.body.readInt();
                  if(!obj["has"] && !obj["isBuy"])
                  {
                     hasBonus = true;
                     break;
                  }
               }
               if(!hasBonus)
               {
                  FaceView.clip.topClip.hideBtnByName("BookshopBtn");
               }
         }
      }
   }
}

