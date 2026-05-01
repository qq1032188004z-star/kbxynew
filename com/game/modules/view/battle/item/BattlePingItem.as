package com.game.modules.view.battle.item
{
   import com.game.global.GlobalConfig;
   import com.game.locators.GameData;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol1198")]
   public class BattlePingItem extends Sprite
   {
      
      public var mcState:MovieClip;
      
      public var txtFPS0:TextField;
      
      public var txtFPS1:TextField;
      
      public var txtFPS2:TextField;
      
      public var spTip:Sprite;
      
      public function BattlePingItem()
      {
         super();
         this.initEvent();
      }
      
      private function initEvent() : void
      {
         this.spTip["btnHide"].addEventListener(MouseEvent.CLICK,this.onHide);
      }
      
      private function onHide(event:MouseEvent) : void
      {
         this.spTip.visible = false;
      }
      
      public function updatePing(num:int) : void
      {
         this.txtFPS0.text = num + "ms";
         this.txtFPS1.text = num + "ms";
         this.txtFPS2.text = num + "ms";
         if(num <= 150)
         {
            this.showTxt(1);
         }
         else if(num <= 300)
         {
            this.showTxt(2);
         }
         else
         {
            this.showTxt(3);
         }
      }
      
      private function showTxt(type:int) : void
      {
         this.txtFPS0.visible = type == 1;
         this.txtFPS1.visible = type == 2;
         this.txtFPS2.visible = type == 3;
         this.mcState.gotoAndStop(type);
         if(type == 3)
         {
            if(this.getPingTime() + 300 < GameData.instance.playerData.systemTimes)
            {
               this.spTip.visible = true;
               GlobalConfig.otherObj["PingTime"] = GameData.instance.playerData.systemTimes;
            }
         }
         else
         {
            this.spTip.visible = false;
         }
      }
      
      private function getPingTime() : Number
      {
         if(Boolean(GlobalConfig.otherObj) && Boolean(GlobalConfig.otherObj.hasOwnProperty("PingTime")))
         {
            return GlobalConfig.otherObj["PingTime"];
         }
         return 0;
      }
   }
}

