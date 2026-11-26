package com.getoffmyroof.rendering
{
   import com.getoffmyroof.popups.PointsPopup;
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
      private var pointsLabel:TextField;
      
      public function PointsPopupRenderer(param1:Entity, param2:GameCamera, param3:DisplayObjectContainer, param4:Object = null)
      {
         super(param1,param2,param3,param4);
         this.m_pointsPopup = param1 as PointsPopup;

         _movieClip.stop();
         _movieClip.visible = false;
         var coin:Sprite = PlayerUIRenderer.makePointsCoin(22);
         coin.x = -23;
         coin.y = -10;
         _container.addChild(coin);

         this.pointsLabel = new TextField();
         this.pointsLabel.x = -1;
         this.pointsLabel.y = -12;
         this.pointsLabel.defaultTextFormat = new TextFormat("Roof HUD",19,0xFFE18A,true);
         this.pointsLabel.embedFonts = true;
         this.pointsLabel.antiAliasType = "advanced";
         this.pointsLabel.autoSize = "left";
         this.pointsLabel.selectable = false;
         this.pointsLabel.mouseEnabled = false;
         this.pointsLabel.filters = [new GlowFilter(0x4A260D,1,3,3,6)];
         _container.addChild(this.pointsLabel);
      }
      
      override public function update(param1:int) : void
      {
         super.update(param1);
         var points:String = "+" + this.m_pointsPopup.points;
         if(this.pointsLabel.text != points)
         {
            this.pointsLabel.text = points;
         }
         if(_container.visible)
         {
            if(_container.alpha <= 0)
            {
               _container.alpha = 0;
               _container.visible = false;
            }
            else
            {
               _container.alpha -= 0.03;
            }
         }
      }
      
      override protected function draw() : void
      {
      }
      
      override public function dispose() : void
      {
         super.dispose();
         this.m_pointsPopup = null;
      }
   }
}

