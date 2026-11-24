package com.getoffmyroof.ui
{
   import SWFStats.Log;
   import com.whatthefawk.audio.AudioEvent;
   import flash.events.Event;
   import flash.events.MouseEvent;
   
   import flash.display.GradientType;
   import flash.geom.Matrix;
   import flash.text.TextField;
   import flash.text.TextFormat;

   [Embed(source="/_assets/assets.swf", symbol="symbol719")]
   public class QuickMuteButton extends GameButton
   {
      
      protected var _muted:Boolean = false;
      
      public function QuickMuteButton()
      {
         addFrameScript(0,this.frame1);
         super();
         if(_audioManager.isMuted)
         {
            this._muted = true;
            gotoAndStop("unmute");
         this.renderSkin("Unmute",false);
         }
         _audioManager.addEventListener(AudioEvent.MUTE,this.onAudioManagerMute,false,0,true);
         _audioManager.addEventListener(AudioEvent.UNMUTE,this.onAudioManagerUnmute,false,0,true);
         x=8;y=474;
         this.renderSkin(this._muted ? "Unmute" : "Mute",false);
      }
      

      private function renderSkin(label:String,book:Boolean) : void
      {
         while(numChildren)removeChildAt(0);
         graphics.clear();graphics.lineStyle(2,0x6B3B13);
         var matrix:Matrix=new Matrix();matrix.createGradientBox(88,27,Math.PI/2,0,-24);
         graphics.beginGradientFill(GradientType.LINEAR,[0xFFF0D0,0xF3C88E],[1,1],[0,255],matrix);
         graphics.drawRoundRect(0,-24,88,27,14);graphics.endFill();
         graphics.lineStyle(1,0xFFF7E4);graphics.drawRoundRect(3,-21,82,21,10);
         var icon:flash.display.Sprite=com.getoffmyroof.rendering.PlayerUIRenderer.makeHudSprite(4,21);
         icon.x=4;icon.y=-21;addChild(icon);
         var text:TextField=new TextField();text.defaultTextFormat=new TextFormat("Roof HUD",15,0x40230E,true);text.embedFonts=true;text.antiAliasType="advanced";text.gridFitType="pixel";text.text=label;text.x=25;text.y=-23;text.width=63;text.height=23;text.selectable=false;text.mouseEnabled=false;addChild(text);
      }
      override protected function onRollOver(event:MouseEvent) : void {alpha=0.9;}
      override protected function onRollOut(event:MouseEvent) : void {alpha=1;}
      override protected function onMouseDown(event:MouseEvent) : void {alpha=0.8;}
      override protected function onMouseUp(event:MouseEvent) : void {alpha=1;}

      internal function frame1() : *
      {
         stop();
      }
      
      private function onAudioManagerMute(param1:Event) : void
      {
         this._muted = true;
         gotoAndStop("unmute");
         this.renderSkin("Unmute",false);
      }
      
      override protected function onClick(param1:MouseEvent) : void
      {
         super.onClick(param1);
         if(!this._muted)
         {
            _audioManager.mute();
            Log.CustomMetric("Clicked Mute","Audio");
         }
         else
         {
            _audioManager.unmute();
            Log.CustomMetric("Clicked UnMute","Audio");
         }
      }
      
      private function onAudioManagerUnmute(param1:Event) : void
      {
         this._muted = false;
         gotoAndStop("mute");
         this.renderSkin("Mute",false);
      }
   }
}

