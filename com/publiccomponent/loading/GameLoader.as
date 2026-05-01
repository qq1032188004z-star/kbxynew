package com.publiccomponent.loading
{
   import com.publiccomponent.URLUtil;
   import flash.events.Event;
   import flash.events.EventDispatcher;
   import flash.net.URLLoader;
   import flash.net.URLLoaderDataFormat;
   import flash.net.URLRequest;
   import flash.utils.ByteArray;
   
   public class GameLoader extends EventDispatcher
   {
      
      private static var instance:GameLoader;
      
      public static const allgamesourceok:String = "allgamesourceok";
      
      private var lib:MaterialLib;
      
      private var fv2:URLLoader;
      
      private var fv1:HurlLoader;
      
      public function GameLoader()
      {
         super();
         this.lib = MaterialLib.getInstance();
      }
      
      public static function getInstance() : GameLoader
      {
         if(instance == null)
         {
            instance = new GameLoader();
         }
         return instance;
      }
      
      private function loadVerfile2() : void
      {
         this.fv2 = new URLLoader();
         this.fv2.dataFormat = URLLoaderDataFormat.BINARY;
         this.fv2.load(new URLRequest("config/ResVersion?v=" + URLUtil.resVer));
         this.fv2.addEventListener(Event.COMPLETE,this.fv2CompHandler);
      }
      
      private function fv2CompHandler(event:Event) : void
      {
         this.fv2.close();
         URLUtil.verxmlOver(this.fv2.data as ByteArray);
         this.fv2 = null;
         this.dispatchEvent(new Event(GameLoader.allgamesourceok));
      }
      
      private function loaderVerXml() : void
      {
         this.fv1 = new HurlLoader("config/config.xml?v=" + new Date().time,null,URLLoaderDataFormat.BINARY);
         this.fv1.addEventListener(Event.COMPLETE,this.verXmlLoadCompHandler);
      }
      
      public function loadgame() : void
      {
         this.loaderVerXml();
      }
      
      private function verXmlLoadCompHandler(event:Event) : void
      {
         this.fv1.removeEventListener(Event.COMPLETE,this.verXmlLoadCompHandler);
         var xmlbytes:ByteArray = this.fv1.data as ByteArray;
         URLUtil.initConfig(XML(xmlbytes.toString()));
         xmlbytes = null;
         this.fv1.close();
         this.fv1 = null;
         this.loadVerfile2();
      }
   }
}

