package
{
   import com.channel.ChannelPool;
   import com.game.global.GlobalConfig;
   import com.game.locators.GameData;
   import com.game.manager.EventManager;
   import com.game.manager.MouseManager;
   import com.game.util.MagicSprite;
   import com.kb.util.CommonDefine;
   import com.publiccomponent.URLUtil;
   import com.publiccomponent.alert.AlertContainer;
   import com.publiccomponent.loading.GameLoader;
   import com.publiccomponent.loading.GreenLoading;
   import com.publiccomponent.loading.Loading;
   import com.publiccomponent.ui.ToolTip;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.ui.ContextMenu;
   import flash.ui.ContextMenuItem;
   import mx.utils.StringUtil;
   import sound.SoundManager;
   
   [SWF(width="970",height="570",backgroundColor="#32CCCC")]
   public class GreenGame extends Sprite
   {
      
      private var loading:Loading;
      
      private var menu:ContextMenu;
      
      private var tid:int;
      
      public function GreenGame()
      {
         super();
         this.loading = GreenLoading.loading;
         EventManager.attachEvent(this.loading,Event.COMPLETE,this.onLoadComponent);
         SoundManager.instance.loadersound();
      }
      
      public static function parseLoginStr(str:String) : Object
      {
         var nowArr:Array = null;
         if(!str)
         {
            return null;
         }
         var myobj:Object = new Object();
         var myarr:Array = str.split("&");
         for(var i:int = 0; i < myarr.length; i++)
         {
            nowArr = myarr[i].split("=");
            myobj[nowArr[0]] = decodeURIComponent(nowArr[1]);
         }
         return myobj;
      }
      
      private function onLoadComponent(evt:Event) : void
      {
         this.loading.setTopTxt("抵制不良游戏，拒绝盗版游戏。,注意自我保护，谨防受骗上当。,适度游戏益脑，沉迷游戏伤身。,合理安排时间，享受健康生活。");
         this.menu = new ContextMenu();
         var item:ContextMenuItem = new ContextMenuItem("4399卡布工作室");
         this.menu.customItems = [item];
         this.menu.builtInItems.loop = false;
         this.menu.builtInItems.zoom = false;
         this.menu.builtInItems.print = false;
         this.menu.builtInItems.play = false;
         this.menu.builtInItems.quality = false;
         this.menu.builtInItems.save = false;
         this.contextMenu = this.menu;
         EventManager.removeEvent(this.loading,Event.COMPLETE,this.onLoadComponent);
         ChannelPool.getChannel();
         GameData.instance;
         ToolTip.stage = stage;
         MouseManager.getInstance().setCursor("");
         ToolTip.setTipProperty(0,12,500,4807716,16777164);
         GameLoader.getInstance().loadgame();
         GameLoader.getInstance().addEventListener(GameLoader.allgamesourceok,this.onAllGameSourceOK);
      }
      
      private function onAllGameSourceOK(event:Event) : void
      {
         GameLoader.getInstance().removeEventListener(GameLoader.allgamesourceok,this.onAllGameSourceOK);
         if(this.isCrossPlat())
         {
            this.getParamsFromPlat();
         }
         else
         {
            this.loadXML();
         }
      }
      
      private function loadXML() : void
      {
         GreenLoading.registerParent(this,0,0);
         AlertContainer.instance.init(this,460,230);
         this.loading.loadXML("加载配置文件..",URLUtil.getSvnVer(URLUtil.getXMLURL()),this.xmlLoadComplement);
      }
      
      private function xmlLoadComplement() : void
      {
         this.loading.loadMaterial(URLUtil.getMaterialList(),this.onMaterialLoaded);
      }
      
      private function onMaterialLoaded() : void
      {
         this.loading.loadMain(CommonDefine.MAIN_MODULE,URLUtil.getGameURL(),this.moduleReady);
      }
      
      private function moduleReady(disPlay:DisplayObject) : void
      {
         this.loading.visible = false;
         this.addChild(disPlay);
         this.swapChildren(GreenLoading.loading,disPlay);
         this.addChild(MagicSprite.instance);
      }
      
      public function isCrossPlat() : Boolean
      {
         var params:Object = null;
         var str:String = null;
         var key:String = null;
         var loaderParams:Object = loaderInfo.parameters;
         if(Boolean(loaderParams.hasOwnProperty("auth_string")) && StringUtil.trim(loaderParams["auth_string"]) != "")
         {
            params = parseLoginStr(loaderParams["auth_string"]);
            GlobalConfig.isCrossPlat = Boolean(params.hasOwnProperty("sig")) && Boolean(params.hasOwnProperty("uid")) && Boolean(params.hasOwnProperty("username")) && Boolean(params.hasOwnProperty("time"));
            str = "\n";
            for(key in params)
            {
               str += key + ":" + params[key] + "\n";
            }
            O.o("isCrossPlat",GlobalConfig.isCrossPlat,str);
         }
         return GlobalConfig.isCrossPlat;
      }
      
      private function getParamsFromPlat() : void
      {
         var params:Object = null;
         var loaderParams:Object = loaderInfo.parameters;
         if(Boolean(loaderParams.hasOwnProperty("auth_string")) && StringUtil.trim(loaderParams["auth_string"]) != "")
         {
            GlobalConfig.token = loaderParams["auth_string"];
            params = parseLoginStr(loaderParams["auth_string"]);
            GlobalConfig.userId = params["uid"];
            GlobalConfig.userName = params["username"];
         }
         this.loadXML();
      }
   }
}

