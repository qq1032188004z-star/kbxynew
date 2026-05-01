package com.game.modules.view.person.actAI
{
   import com.core.observer.MessageEvent;
   import com.core.observer.Observer;
   import com.game.event.EventConst;
   import com.game.facade.ApplicationFacade;
   import com.game.locators.EventDefine;
   import com.game.locators.GameData;
   import com.game.modules.view.task.TaskView;
   import com.game.util.IdName;
   import com.game.util.SceneAIBase;
   import flash.display.MovieClip;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.filters.GlowFilter;
   import flash.system.ApplicationDomain;
   
   public class NPC801532 extends SceneAIBase
   {
      
      private var special:int;
      
      private var istask:int = 0;
      
      private var myname:String = "";
      
      private var _dy:Number = 0;
      
      private var _type:int;
      
      private var _mcList:Vector.<MovieClip>;
      
      private var clickList:Array = [];
      
      public function NPC801532(param:Object)
      {
         this.istask = param.istask;
         this.special = param.special;
         this.myname = param.name;
         this.spriteName = IdName.npc(param.sequenceID);
         this._dy = param.dymaicY;
         this._type = param.type;
         this.sequenceID = param.sequenceID;
         if(this.getValueOfSpecifiedBit(12))
         {
            if(Boolean(GameData.instance.playerData.roleType & 1 > 0))
            {
               param.url += "_1";
            }
            else
            {
               param.url += "_2";
            }
         }
         super(param);
         this._mcList = new Vector.<MovieClip>();
         param.url += ".swf";
         Observer.getInstance().addEventListener(EventConst.TASK_DIALOG_FUNCTION_ITEM,this.onTaskDialogItem);
      }
      
      public function getValueOfSpecifiedBit(bit:int) : Boolean
      {
         if(bit > 16 || bit <= 0)
         {
            return false;
         }
         return (this.istask & Math.pow(2,bit - 1)) > 0 ? true : false;
      }
      
      override public function load(... rest) : void
      {
         super.load(this.onLoadComplete);
      }
      
      override public function removeEvent() : void
      {
      }
      
      private function onTaskDialogItem(event:MessageEvent) : void
      {
         var t_dialogid:int = int(event.body.dialogID);
         if(t_dialogid == 334800130 || t_dialogid == 334800131 || t_dialogid == 334800132)
         {
            if(this.clickList.indexOf(t_dialogid) == -1)
            {
               this.clickList.push(t_dialogid);
               if(this.clickList.length >= this._mcList.length)
               {
                  ApplicationFacade.getInstance().dispatch(EventConst.ONCLICKNPC,{
                     "id":this.sequenceID,
                     "type":this._type
                  });
               }
            }
         }
      }
      
      public function onLoadComplete(evt:Event) : void
      {
         var cls:Class = null;
         var i:int = 0;
         var domain:ApplicationDomain = evt.currentTarget.applicationDomain as ApplicationDomain;
         if(domain != null && Boolean(domain.getDefinition("npc")))
         {
            cls = domain.getDefinition("npc") as Class;
            this.sceneAIClip = new cls() as MovieClip;
            addChild(sceneAIClip);
         }
         if(Boolean(this.sceneAIClip))
         {
            i = 0;
            while(Boolean(sceneAIClip["mc" + i]))
            {
               this._mcList.push(sceneAIClip["mc" + i]);
               this._mcList[i].addEventListener(MouseEvent.CLICK,this.onMouseClick);
               this._mcList[i].addEventListener(MouseEvent.ROLL_OVER,this.onMouseRollOver);
               i++;
            }
         }
         GameData.instance.dispatchEvent(new MessageEvent(EventDefine.NPC_LOAD_OK));
      }
      
      private function onMouseRollOver(evt:MouseEvent) : void
      {
         evt.stopImmediatePropagation();
         evt.currentTarget.filters = [new GlowFilter(16777215,1,10,10,2,1,false,false)];
         evt.currentTarget.addEventListener(MouseEvent.ROLL_OUT,this.onMouseRollOut);
      }
      
      private function onMouseRollOut(evt:MouseEvent) : void
      {
         evt.stopImmediatePropagation();
         evt.currentTarget.removeEventListener(MouseEvent.ROLL_OUT,this.onMouseRollOut);
         evt.currentTarget.filters = null;
      }
      
      private function onMouseClick(evt:MouseEvent) : void
      {
         var dialogId:int = 0;
         evt.stopImmediatePropagation();
         var index:int = int(this._mcList.indexOf(evt.currentTarget));
         if(index != -1)
         {
            dialogId = 334800130 + index;
            if(this.clickList.indexOf(dialogId) != -1)
            {
               return;
            }
            TaskView.instance.onGetDialogBack({
               "npcid":801532,
               "itemcount":0,
               "dialogId":dialogId,
               "subtaskID":3348001,
               "taskID":3348000
            });
         }
      }
      
      override public function dispos() : void
      {
         if(Boolean(this._mcList))
         {
            this._mcList = null;
         }
         if(Boolean(this.clickList))
         {
            this.clickList = null;
         }
         super.dispos();
      }
      
      private function onRemoveMaster() : void
      {
         ApplicationFacade.getInstance().dispatch(EventConst.HIDE_GAMEPERSON,{"type":1});
      }
      
      private function showMaster() : void
      {
         ApplicationFacade.getInstance().dispatch(EventConst.HIDE_GAMEPERSON,{"type":2});
      }
   }
}

