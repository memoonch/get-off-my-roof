package com.getoffmyroof.preloader
{
   import com.getoffmyroof.engine.GameEngine;
   import com.getoffmyroof.engine.GameComponents;
   import com.getoffmyroof.ui.QuickMuteButton;
   import flash.display.MovieClip;
   import flash.display.GradientType;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.geom.Matrix;
   import flash.text.TextField;
   import flash.text.TextFormat;
   import flash.utils.getTimer;
   import fog.as3.assets.LogoFly_LogoFlySprite;
   import fog.as3.FogDevAPI;
   
   [SWF(width="960", height="540", backgroundColor="#161b22", frameRate="30")]
   public class FogDevPreloader extends MovieClip
   {
      
      public var FogAPI:FogDevAPI;
      private var loadingScreen:Sprite;
      private var progressFill:Sprite;
      private var progressLabel:TextField;
      private var startedAt:int;
      private var previewDuration:Number;
      
      public function FogDevPreloader()
      {
         super();
         stop();
         addFrameScript(1,this.frame2);
         addEventListener(Event.ADDED_TO_STAGE,this.onAddedToStage,false,0,true);
      }
      
      public function afterPreloader(param1:Event) : void
      {
         if(GameComponents.instance != null)
         {
            return;
         }
         var _loc2_:GameEngine = new GameEngine();
         _loc2_.scaleX = _loc2_.scaleY = 1.125;
         _loc2_.initFogDevAPI(this.FogAPI);
         addChildAt(_loc2_,0);
         stop();
      }
      
      public function onAddedToStage(param1:Event) : void
      {
         removeEventListener(Event.ADDED_TO_STAGE,this.onAddedToStage);
         stage.scaleMode="showAll";
         stage.align="";
         this.startedAt = getTimer();
         this.previewDuration = Math.min(60,Number(loaderInfo.parameters.previewLoader) || 0);
         this.showLoadingScreen();
         addEventListener(Event.ENTER_FRAME,this.startWhenLoaded,false,0,true);
      }

      private function showLoadingScreen() : void
      {
         this.loadingScreen = new Sprite();
         var shade:Matrix = new Matrix();
         shade.createGradientBox(960,540,0);
         this.loadingScreen.graphics.beginGradientFill(GradientType.RADIAL,[0x263241,0x151B24],[1,1],[0,255],shade);
         this.loadingScreen.graphics.drawRect(0,0,960,540);
         this.loadingScreen.graphics.endFill();

         var logo:Sprite = new LogoFly_LogoFlySprite();
         var scale:Number = Math.min(376 / logo.width,221 / logo.height);
         logo.scaleX = logo.scaleY = scale;
         logo.x = (960 - logo.width) * 0.5;
         logo.y = 129 + (221 - logo.height) * 0.5;
         this.loadingScreen.addChild(logo);

         this.loadingScreen.graphics.beginFill(0x111720);
         this.loadingScreen.graphics.drawRoundRect(330,373,300,9,9);
         this.loadingScreen.graphics.endFill();
         this.loadingScreen.graphics.beginFill(0x4A5360);
         this.loadingScreen.graphics.drawRoundRect(331,374,298,7,7);
         this.loadingScreen.graphics.endFill();

         this.progressFill = new Sprite();
         this.progressFill.x = 331;
         this.progressFill.y = 374;
         shade.createGradientBox(298,7,0);
         this.progressFill.graphics.beginGradientFill(GradientType.LINEAR,[0xE6A13E,0xFFE3A0],[1,1],[0,255],shade);
         this.progressFill.graphics.drawRoundRect(0,0,298,7,7);
         this.progressFill.graphics.endFill();
         this.progressFill.scaleX = 0;
         this.loadingScreen.addChild(this.progressFill);
         this.progressLabel = new TextField();
         this.progressLabel.defaultTextFormat = new TextFormat("_sans",16,0xFFE3A0,true,null,null,null,null,"center");
         this.progressLabel.x = 330;
         this.progressLabel.y = 391;
         this.progressLabel.width = 300;
         this.progressLabel.height = 26;
         this.progressLabel.selectable = false;
         this.progressLabel.mouseEnabled = false;
         this.progressLabel.text = "0%";
         this.loadingScreen.addChild(this.progressLabel);
         addChild(this.loadingScreen);
      }

      private function startWhenLoaded(param1:Event) : void
      {
         var elapsed:Number = (getTimer() - this.startedAt) / 1000;
         if(loaderInfo.bytesTotal > 0)
         {
            var progress:Number = Math.min(1,loaderInfo.bytesLoaded / loaderInfo.bytesTotal);
            if(this.previewDuration > 0)progress = Math.min(progress,elapsed / this.previewDuration);
            this.progressFill.scaleX = progress;
            var percentage:String = Math.floor(progress * 100) + "%";
            if(this.progressLabel.text != percentage)this.progressLabel.text = percentage;
         }
         if(framesLoaded < totalFrames || loaderInfo.bytesLoaded < loaderInfo.bytesTotal || elapsed < this.previewDuration)
         {
            return;
         }
         removeEventListener(Event.ENTER_FRAME,this.startWhenLoaded);
         removeChild(this.loadingScreen);
         this.loadingScreen = null;
         this.progressFill = null;
         this.progressLabel = null;
         // Keep the legacy API available for existing results/score code.
         // Its sponsor preloader is never started or displayed.
         this.FogAPI = new FogDevAPI({
            "id":"4d8c96dfdd99d",
            "root":this.root
         });
         this.afterPreloader(null);
         if(loaderInfo.parameters.previewOutro == "1")
         {
            GameComponents.instance.getScreenManager().setScreen("OutroScreen");
         }
         // Initialize the engine before constructing the final frame's linked objects.
         gotoAndStop(totalFrames);
         for(var i:int = numChildren - 1; i >= 0; i--)
         {
            if(getChildAt(i) is QuickMuteButton)
            {
               removeChildAt(i);
            }
            else if(getChildAt(i) != GameComponents.instance.getGameEngine())
            {
               getChildAt(i).scaleX *= 1.125;
               getChildAt(i).scaleY *= 1.125;
               getChildAt(i).x *= 1.125;
               getChildAt(i).y *= 1.125;
            }
         }
      }

      internal function frame2() : *
      {
         stop();
      }
   }
}


