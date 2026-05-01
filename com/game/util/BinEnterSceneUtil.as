package com.game.util
{
   import com.game.event.EventConst;
   import com.game.facade.ApplicationFacade;
   import com.game.locators.GameData;
   import com.game.modules.control.task.TaskList;
   import com.game.modules.view.FaceView;
   import com.game.modules.view.MapView;
   import com.publiccomponent.alert.Alert;
   import com.publiccomponent.events.InterfaceEvent;
   
   public class BinEnterSceneUtil
   {
      
      public function BinEnterSceneUtil()
      {
         super();
      }
      
      private static function onRefineAlerClose(param1:String, param2:Object) : void
      {
         if(param1 == "确定")
         {
            GameData.instance.playerData.refineState = false;
            ApplicationFacade.getInstance().dispatch(EventConst.STOPREFINE);
         }
      }
      
      public static function enterScene(param1:int) : void
      {
         if(param1 == 2104)
         {
            if(!TaskList.getInstance().hasBeenComplete(2004005))
            {
               new Alert().showOne("要完成任务“九齿钉耙”方可进入该场景哦");
               return;
            }
         }
         if(param1 == -1)
         {
            if(GameData.instance.playerData.family_id > 0)
            {
               ApplicationFacade.getInstance().dispatch(EventConst.ENTER_FAMILY_BASE,GameData.instance.playerData.family_id);
            }
            else
            {
               new FloatAlert().show(MapView.instance.stage,350,400,"你还没有加入家族哦！",5,300);
            }
            return;
         }
         if(param1 == -2)
         {
            FaceView.clip.dispatchEvent(new InterfaceEvent(InterfaceEvent.FACECLIPCLICK,{"code":37}));
         }
         if(param1 == -3)
         {
            FaceView.clip.dispatchEvent(new InterfaceEvent(InterfaceEvent.FACECLIPCLICK,{"code":41}));
         }
         if(param1 == 30007)
         {
            if(!TaskList.getInstance().hasBeenComplete(3019001))
            {
               new Alert().showOne("要完成任务“摘椰子的老猴”方可进入该场景哦");
               return;
            }
         }
         if(param1 == 7004)
         {
            if(!GameData.instance.playerData.isVip)
            {
               new Alert().showVip("只有成为VIP才能进该场景哦。");
               return;
            }
         }
         GameData.instance.playerData.currentScenenId = param1;
         if(Boolean(GameData.instance.playerData.bobOwner))
         {
            new Alert().showSureOrCancel("是否要离开擂台？",onCloseBobHandler,{"value":param1});
            return;
         }
         if(GameData.instance.playerData.refineState)
         {
            new Alert().showSureOrCancel("确定停止炼制？",onRefineAlerClose);
            return;
         }
         ApplicationFacade.getInstance().dispatch(EventConst.ENTERSCENE,param1);
         ApplicationFacade.getInstance().dispatch(EventConst.CLEARUI);
      }
      
      private static function onCloseBobHandler(param1:String, param2:Object) : void
      {
         if(param1 == "确定")
         {
            ApplicationFacade.getInstance().dispatch(EventConst.ENTERSCENE,param2.value);
         }
      }
   }
}

