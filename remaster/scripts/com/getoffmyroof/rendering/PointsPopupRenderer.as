package com.getoffmyroof.rendering
{
   import com.getoffmyroof.engine.GameComponents;
   import com.getoffmyroof.popups.PointsPopup;
   import com.getoffmyroof.screens.GameScreen;
   import com.whatthefawk.entity.Entity;
   import com.whatthefawk.entity.GameCamera;
   import com.whatthefawk.rendering.MovieClipRenderer;
   import flash.display.DisplayObjectContainer;
   import flash.display.Sprite;
   import flash.filters.GlowFilter;
   import flash.text.TextField;
   import flash.text.TextFormat;
   
   public class PointsPopupRenderer extends MovieClipRenderer
   {
      
      private var m_pointsPopup:PointsPopup;
      private var popupArt:Sprite;
      private var pointsLabel:TextField;
      private var ageMs:int = 0;
      private static const HOLD_MS:int = 180;
      private static const FADE_MS:int = 800;
      
      public function PointsPopupRenderer(param1:Entity, param2:GameCamera, param3:DisplayObjectContainer, param4:Object = null)
      {
         super(param1,param2,param3,param4);
         this.m_pointsPopup = param1 as PointsPopup;

         _movieClip.stop();
         _movieClip.visible = false;
         this.popupArt = new Sprite();
         this.popupArt.mouseEnabled = false;
         this.popupArt.mouseChildren = false;
         this.popupArt.visible = false;
         var coinSize:Number = 27;
         var coin:Sprite = PlayerUIRenderer.makePointsCoin(coinSize);
         coin.x = -15 - coinSize * 0.5;
         coin.y = -coinSize * 0.5;
         this.popupArt.addChild(coin);
         var screen:GameScreen = GameComponents.instance.getComponent("GameScreen") as GameScreen;
         screen.addChildAt(this.popupArt,screen.getChildIndex(screen.playerArtLayer) + 1);

         this.pointsLabel = new TextField();
         this.pointsLabel.x = 1;
         this.pointsLabel.y = -12;
         this.pointsLabel.defaultTextFormat = new TextFormat("Roof HUD",19,0xFFE18A,true);
         this.pointsLabel.embedFonts = true;
         this.pointsLabel.antiAliasType = "advanced";
         this.pointsLabel.autoSize = "left";
         this.pointsLabel.selectable = false;
         this.pointsLabel.mouseEnabled = false;
         this.pointsLabel.filters = [new GlowFilter(0x4A260D,1,3,3,6)];
         this.popupArt.addChild(this.pointsLabel);
      }
      
      override public function update(param1:int) : void
      {
         super.update(param1);
         var points:String = "+" + this.m_pointsPopup.points;
         if(this.pointsLabel.text != points)
         {
            this.pointsLabel.text = points;
         }
         this.ageMs += param1;
         this.popupArt.visible = _container.visible;
         this.popupArt.x = _container.x + 106.6666667;
         this.popupArt.y = _container.y;
         this.popupArt.scaleX = _container.scaleX;
         this.popupArt.scaleY = _container.scaleY;
         this.popupArt.alpha = Math.max(0,1-Math.max(0,this.ageMs-HOLD_MS)/FADE_MS);
      }
      
      override protected function draw() : void
      {
      }
      
      override public function dispose() : void
      {
         if(this.popupArt.parent != null)this.popupArt.parent.removeChild(this.popupArt);
         this.popupArt = null;
         super.dispose();
         this.m_pointsPopup = null;
      }
   }
}

