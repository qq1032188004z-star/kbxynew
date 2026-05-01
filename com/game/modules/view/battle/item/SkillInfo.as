package com.game.modules.view.battle.item
{
   import com.game.Tools.AttributeCharacterIcon;
   import com.publiccomponent.loading.XMLLocator;
   import flash.display.DisplayObjectContainer;
   import flash.display.Sprite;
   import flash.text.TextField;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol758")]
   public class SkillInfo extends Sprite
   {
      
      private static var _instance:SkillInfo;
      
      private static const MAX_SKILLS:int = 4;
      
      public var skill1name:TextField;
      
      public var skill2name:TextField;
      
      public var skill3name:TextField;
      
      public var skill4name:TextField;
      
      public var skill1time:TextField;
      
      public var skill2time:TextField;
      
      public var skill3time:TextField;
      
      public var skill4time:TextField;
      
      public var skill1power:TextField;
      
      public var skill2power:TextField;
      
      public var skill3power:TextField;
      
      public var skill4power:TextField;
      
      private var _attAry:Vector.<AttributeCharacterIcon>;
      
      private var tipparent:DisplayObjectContainer;
      
      public function SkillInfo()
      {
         super();
         this._attAry = new Vector.<AttributeCharacterIcon>();
         for(var i:int = 0; i < MAX_SKILLS; i++)
         {
            this._attAry.push(new AttributeCharacterIcon());
            this._attAry[i].isShowAttWord = false;
            this._attAry[i].scaleY = this._attAry[i].scaleX = 0.7;
            this._attAry[i].x = 115;
            this._attAry[i].y = 13 + 34 * i;
            this.addChild(this._attAry[i]);
         }
      }
      
      public static function instance() : SkillInfo
      {
         if(_instance == null)
         {
            _instance = new SkillInfo();
         }
         return _instance;
      }
      
      public function setShow(showSkill:Array, parent:DisplayObjectContainer, x:int, y:int) : void
      {
         var i:int = 0;
         var slot:int = 0;
         var xml:XML = null;
         var l:int = showSkill.length > MAX_SKILLS ? MAX_SKILLS : int(showSkill.length);
         for(i = 0; i < l; i++)
         {
            xml = XMLLocator.getInstance().getSkill(showSkill[i].skillid);
            if(Boolean(xml))
            {
               slot = i + 1;
               this["skill" + slot + "name"].text = "" + xml.name;
               this["skill" + slot + "time"].text = "PP:" + showSkill[i].time + "/" + showSkill[i].maxtime;
               this["skill" + slot + "power"].text = "威力值:" + (int(xml.power) == 0 ? "--" : xml.power);
               this["skill" + slot + "name"].visible = true;
               this["skill" + slot + "time"].visible = true;
               this["skill" + slot + "power"].visible = true;
               this._attAry[i].visible = true;
               this._attAry[i].id = xml.elem;
            }
         }
         for(i = MAX_SKILLS - 1; i >= l; i--)
         {
            slot = i + 1;
            this["skill" + slot + "name"].visible = false;
            this["skill" + slot + "time"].visible = false;
            this["skill" + slot + "power"].visible = false;
            this._attAry[i].visible = false;
         }
         this.x = x;
         this.y = y;
         parent.addChild(this);
         this.tipparent = parent;
      }
      
      public function destroy() : void
      {
         var att:AttributeCharacterIcon = null;
         this.hide();
         if(Boolean(this._attAry))
         {
            for each(att in this._attAry)
            {
               att.dispose();
            }
            this._attAry = null;
         }
         _instance = null;
      }
      
      public function hide() : void
      {
         if(Boolean(this.tipparent))
         {
            if(this.tipparent.contains(this))
            {
               this.tipparent.removeChild(this);
            }
            this.tipparent = null;
         }
      }
   }
}

