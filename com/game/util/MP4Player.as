package com.game.util
{
   import flash.display.Sprite;
   import flash.display.Stage;
   import flash.events.AsyncErrorEvent;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.events.NetStatusEvent;
   import flash.events.SecurityErrorEvent;
   import flash.events.TimerEvent;
   import flash.events.VideoEvent;
   import flash.geom.Point;
   import flash.media.Video;
   import flash.net.NetConnection;
   import flash.net.NetStream;
   import flash.utils.Timer;
   
   public class MP4Player extends Sprite
   {
      
      private static var _instance:MP4Player;
      
      private static var _stage:Stage;
      
      private static const CTRL_H:Number = 30;
      
      private static const BTN_W:Number = 24;
      
      private static const TRACK_PAD:Number = 8;
      
      private static const THUMB_R:Number = 6;
      
      private var _bg:Sprite;
      
      private var _video:Video;
      
      private var _controlBar:Sprite;
      
      private var _playPauseBtn:Sprite;
      
      private var _progressTrack:Sprite;
      
      private var _progressFill:Sprite;
      
      private var _progressThumb:Sprite;
      
      private var _nc:NetConnection;
      
      private var _ns:NetStream;
      
      private var _onComplete:Function;
      
      private var _videoX:Number = 0;
      
      private var _videoY:Number = 0;
      
      private var _duration:Number = 0;
      
      private var _trackW:Number = 0;
      
      private var _isPaused:Boolean = false;
      
      private var _isMouseDown:Boolean = false;
      
      private var _isDragging:Boolean = false;
      
      private var _isSeeking:Boolean = false;
      
      private var _timer:Timer;
      
      public function MP4Player(lock:_SingletonLock)
      {
         super();
         if(!lock)
         {
            throw new Error("请使用 MP4Player.getInstance() 获取实例");
         }
         this._drawBg();
      }
      
      public static function set stage(value:Stage) : void
      {
         _stage = value;
      }
      
      public static function getInstance() : MP4Player
      {
         if(!_instance)
         {
            _instance = new MP4Player(new _SingletonLock());
         }
         return _instance;
      }
      
      private function _drawBg() : void
      {
         this._bg = new Sprite();
         this._bg.graphics.beginFill(0,0.95);
         this._bg.graphics.drawRect(0,0,970,570);
         this._bg.graphics.endFill();
         addChild(this._bg);
      }
      
      public function play(url:String, onComplete:Function = null, videoX:Number = 200, videoY:Number = 105) : void
      {
         this._onComplete = onComplete;
         this._videoX = videoX;
         this._videoY = videoY;
         this._isPaused = false;
         this._isMouseDown = false;
         this._duration = 0;
         this._cleanupFLV();
         this._cleanupControls();
         if(Boolean(this._ns))
         {
            this._ns.close();
         }
         if(Boolean(this._video))
         {
            if(Boolean(this._video.parent))
            {
               removeChild(this._video);
            }
            this._video.clear();
         }
         this._video = new Video();
         this._video.x = videoX;
         this._video.y = videoY;
         addChild(this._video);
         this._nc = new NetConnection();
         this._nc.addEventListener(NetStatusEvent.NET_STATUS,this._onNetStatus);
         this._nc.addEventListener(SecurityErrorEvent.SECURITY_ERROR,this._onSecurityError);
         this._nc.addEventListener(AsyncErrorEvent.ASYNC_ERROR,this._onAsyncError);
         this._nc.connect(null);
         this._ns = new NetStream(this._nc);
         this._ns.client = {
            "onMetaData":this._onMetaData,
            "onPlayStatus":this._onPlayStatus
         };
         this._ns.addEventListener(NetStatusEvent.NET_STATUS,this._onNetStatus);
         this._ns.addEventListener(AsyncErrorEvent.ASYNC_ERROR,this._onAsyncError);
         this._video.attachNetStream(this._ns);
         this._ns.play(url);
         if(Boolean(_stage) && !parent)
         {
            _stage.addChild(this);
         }
      }
      
      private function _onMetaData(info:Object) : void
      {
         if(!this._video)
         {
            return;
         }
         var vw:Number = Number(Number(info.width) || this._video.width);
         var vh:Number = Number(Number(info.height) || this._video.height);
         this._video.width = vw;
         this._video.height = vh;
         this._duration = Number(info.duration) || 0;
         this._buildControls(vw,vh);
      }
      
      private function _buildControls(vw:Number, vh:Number) : void
      {
         this._cleanupControls();
         this._trackW = vw - BTN_W - TRACK_PAD * 3;
         this._controlBar = new Sprite();
         this._controlBar.x = this._videoX;
         this._controlBar.y = this._videoY + vh + 4;
         this._controlBar.graphics.beginFill(1710618,0.9);
         this._controlBar.graphics.drawRoundRect(0,0,vw,CTRL_H,6,6);
         this._controlBar.graphics.endFill();
         this._playPauseBtn = new Sprite();
         this._playPauseBtn.x = 4;
         this._playPauseBtn.y = (CTRL_H - BTN_W) * 0.5;
         this._playPauseBtn.buttonMode = true;
         this._playPauseBtn.addEventListener(MouseEvent.CLICK,this._onPlayPauseClick);
         this._drawPauseIcon(this._playPauseBtn);
         this._controlBar.addChild(this._playPauseBtn);
         var trackX:Number = BTN_W + TRACK_PAD * 2;
         var trackY:Number = (CTRL_H - 4) * 0.5;
         this._progressTrack = new Sprite();
         this._progressTrack.x = trackX;
         this._progressTrack.y = trackY;
         this._progressTrack.graphics.beginFill(5592405);
         this._progressTrack.graphics.drawRoundRect(0,0,this._trackW,4,2,2);
         this._progressTrack.graphics.endFill();
         this._progressTrack.graphics.beginFill(0,0);
         this._progressTrack.graphics.drawRect(0,-8,this._trackW,20);
         this._progressTrack.graphics.endFill();
         this._progressTrack.buttonMode = true;
         this._progressTrack.addEventListener(MouseEvent.MOUSE_DOWN,this._onTrackDown);
         this._controlBar.addChild(this._progressTrack);
         this._progressFill = new Sprite();
         this._progressFill.x = trackX;
         this._progressFill.y = trackY;
         this._progressFill.mouseEnabled = false;
         this._controlBar.addChild(this._progressFill);
         this._progressThumb = new Sprite();
         this._progressThumb.graphics.beginFill(16777215);
         this._progressThumb.graphics.drawCircle(0,0,THUMB_R);
         this._progressThumb.graphics.endFill();
         this._progressThumb.x = trackX;
         this._progressThumb.y = CTRL_H * 0.5;
         this._progressThumb.buttonMode = true;
         this._progressThumb.addEventListener(MouseEvent.MOUSE_DOWN,this._onThumbDown);
         this._controlBar.addChild(this._progressThumb);
         addChild(this._controlBar);
         this._timer = new Timer(200);
         this._timer.addEventListener(TimerEvent.TIMER,this._onTimer);
         this._timer.start();
      }
      
      private function _drawPauseIcon(sp:Sprite) : void
      {
         sp.graphics.clear();
         sp.graphics.beginFill(16777215);
         sp.graphics.drawRect(2,3,7,BTN_W - 6);
         sp.graphics.drawRect(14,3,7,BTN_W - 6);
         sp.graphics.endFill();
      }
      
      private function _drawPlayIcon(sp:Sprite) : void
      {
         sp.graphics.clear();
         sp.graphics.beginFill(16777215);
         sp.graphics.moveTo(4,2);
         sp.graphics.lineTo(4,BTN_W - 2);
         sp.graphics.lineTo(BTN_W + 2,BTN_W * 0.5);
         sp.graphics.lineTo(4,2);
         sp.graphics.endFill();
      }
      
      private function _onPlayPauseClick(e:MouseEvent) : void
      {
         if(!this._ns)
         {
            return;
         }
         this._isPaused = !this._isPaused;
         this._ns.togglePause();
         if(this._isPaused)
         {
            this._drawPlayIcon(this._playPauseBtn);
         }
         else
         {
            this._drawPauseIcon(this._playPauseBtn);
         }
      }
      
      private function _onTimer(e:TimerEvent) : void
      {
         if(this._isDragging || !this._ns || this._duration <= 0)
         {
            return;
         }
         this._updateFill(Math.min(this._ns.time / this._duration,1));
      }
      
      private function _updateFill(ratio:Number) : void
      {
         var fillW:Number = Math.max(0,this._trackW * ratio);
         this._progressFill.graphics.clear();
         if(fillW > 0)
         {
            this._progressFill.graphics.beginFill(43775);
            this._progressFill.graphics.drawRoundRect(0,0,fillW,4,2,2);
            this._progressFill.graphics.endFill();
         }
         this._progressThumb.x = this._progressTrack.x + fillW;
      }
      
      private function _onTrackDown(e:MouseEvent) : void
      {
         this._startStageDrag();
         var ratio:Number = Math.max(0,Math.min(e.localX / this._trackW,1));
         this._updateFill(ratio);
         this._seekTo(ratio);
         e.stopPropagation();
      }
      
      private function _onThumbDown(e:MouseEvent) : void
      {
         this._startStageDrag();
         e.stopPropagation();
      }
      
      private function _startStageDrag() : void
      {
         this._isMouseDown = true;
         var s:Stage = _stage || this.stage;
         if(Boolean(s))
         {
            s.addEventListener(MouseEvent.MOUSE_MOVE,this._onDragMove);
            s.addEventListener(MouseEvent.MOUSE_UP,this._onDragUp);
         }
      }
      
      private function _onDragMove(e:MouseEvent) : void
      {
         if(!this._isMouseDown || !this._controlBar)
         {
            return;
         }
         this._isDragging = true;
         var ratio:Number = this._calcRatio(e.stageX);
         this._updateFill(ratio);
         this._seekTo(ratio);
      }
      
      private function _onDragUp(e:MouseEvent) : void
      {
         var ratio:Number = NaN;
         if(!this._isMouseDown)
         {
            return;
         }
         this._isMouseDown = false;
         this._isDragging = false;
         var s:Stage = _stage || this.stage;
         if(Boolean(s))
         {
            s.removeEventListener(MouseEvent.MOUSE_MOVE,this._onDragMove);
            s.removeEventListener(MouseEvent.MOUSE_UP,this._onDragUp);
         }
         if(Boolean(this._controlBar))
         {
            ratio = this._calcRatio(e.stageX);
            this._updateFill(ratio);
            this._seekTo(ratio);
         }
      }
      
      private function _calcRatio(stageX:Number) : Number
      {
         var localX:Number = this._controlBar.globalToLocal(new Point(stageX,0)).x - this._progressTrack.x;
         return Math.max(0,Math.min(localX / this._trackW,1));
      }
      
      private function _seekTo(ratio:Number) : void
      {
         if(!this._ns || this._duration <= 0)
         {
            return;
         }
         this._isSeeking = true;
         this._ns.seek(this._duration * ratio);
         this._updateFill(ratio);
      }
      
      private function _cleanupControls() : void
      {
         if(Boolean(this._timer))
         {
            this._timer.stop();
            this._timer.removeEventListener(TimerEvent.TIMER,this._onTimer);
            this._timer = null;
         }
         var s:Stage = _stage || this.stage;
         if(Boolean(s))
         {
            s.removeEventListener(MouseEvent.MOUSE_MOVE,this._onDragMove);
            s.removeEventListener(MouseEvent.MOUSE_UP,this._onDragUp);
         }
         this._isMouseDown = false;
         this._isDragging = false;
         if(Boolean(this._controlBar) && Boolean(this._controlBar.parent))
         {
            removeChild(this._controlBar);
         }
         this._controlBar = null;
         this._playPauseBtn = null;
         this._progressTrack = null;
         this._progressFill = null;
         this._progressThumb = null;
      }
      
      private function _cleanupFLV() : void
      {
      }
      
      private function _onFLVComplete(e:VideoEvent) : void
      {
         this._cleanupFLV();
         if(Boolean(parent))
         {
            parent.removeChild(this);
         }
         dispatchEvent(new Event(Event.COMPLETE));
         if(this._onComplete != null)
         {
            this._onComplete();
         }
      }
      
      private function _onSecurityError(e:SecurityErrorEvent) : void
      {
         O.o("SecurityError",e);
      }
      
      private function _onAsyncError(e:AsyncErrorEvent) : void
      {
         O.o("AsyncError",e);
      }
      
      private function _onPlayStatus(info:Object) : void
      {
         if(info.code == "NetStream.Play.Complete")
         {
            this.dispatchComplete();
         }
      }
      
      private function _onNetStatus(e:NetStatusEvent) : void
      {
         if(e.info.code == "NetStream.Play.Failed")
         {
            O.o("NetStatus",e.info.code,e.info.description);
         }
         else
         {
            O.o("NetStatus",e.info.code);
         }
         if(e.info.code == "NetStream.Play.Start")
         {
            this._isSeeking = false;
         }
         else if(e.info.code == "NetStream.Play.Stop")
         {
            if(!this._isSeeking)
            {
               this.dispatchComplete();
            }
         }
      }
      
      public function dispatchComplete() : void
      {
         this._cleanupControls();
         if(Boolean(this._ns))
         {
            this._ns.removeEventListener(NetStatusEvent.NET_STATUS,this._onNetStatus);
         }
         if(Boolean(parent))
         {
            parent.removeChild(this);
         }
         dispatchEvent(new Event(Event.COMPLETE));
         if(this._onComplete != null)
         {
            this._onComplete();
         }
      }
      
      public function stop() : void
      {
         if(Boolean(this._ns))
         {
            this._ns.close();
         }
      }
      
      override public function get width() : Number
      {
         return 970;
      }
      
      override public function get height() : Number
      {
         return 570;
      }
   }
}

class _SingletonLock
{
   
   public function _SingletonLock()
   {
      super();
   }
}
