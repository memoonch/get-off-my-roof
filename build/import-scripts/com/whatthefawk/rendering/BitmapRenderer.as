package com.whatthefawk.rendering
{
   import com.whatthefawk.entity.Entity;
   import com.whatthefawk.entity.GameCamera;
   import flash.display.Bitmap;
   import flash.display.BitmapData;
   import flash.display.DisplayObjectContainer;
   import flash.display.GradientType;
   import flash.display.Sprite;
   import flash.display.MovieClip;
   import flash.geom.Matrix;
   import flash.utils.getDefinitionByName;
   import flash.utils.getQualifiedClassName;
   import com.getoffmyroof.engine.GameComponents;
   
   public class BitmapRenderer extends ARenderer
   {
      
      private var m_bmp:Bitmap;
      private var m_remaster:Sprite;
      private var m_ownsBitmap:Boolean = false;
      
      public function BitmapRenderer(param1:Entity, param2:GameCamera, param3:DisplayObjectContainer, param4:Object)
      {
         var _loc5_:Sprite = null;
         var _loc6_:BitmapData = null;
         super(param1,param2,param3);
         if(param1.type == "PooRockProjectile")
         {
            var sourceRock:Sprite = param4.sprite as Sprite;
            var bounds:flash.geom.Rectangle = sourceRock.getBounds(sourceRock);
            _viewBoxWidth = bounds.width;
            _viewBoxHeight = bounds.height;
            var rockClass:Class = getDefinitionByName(getQualifiedClassName(sourceRock)) as Class;
            var rock:Sprite = new rockClass() as Sprite;
            rock.x = -bounds.x - _viewBoxWidth * 0.5;
            rock.y = -bounds.y - _viewBoxHeight * 0.5;
            this.attachRemasterArt(rock);
            return;
         }
         if(param1.type == "PooProjectile" || param1.type == "PooHomingProjectile" || param1.type == "PooBombProjectile")
         {
            var drop:Sprite = this.createDroppingArt();
            _viewBoxWidth = param4.sprite.width;
            _viewBoxHeight = param4.sprite.height;
            if(param1.type == "PooBombProjectile")
            {
               drop.width = _viewBoxWidth;
               drop.height = _viewBoxHeight;
               var dropBounds:flash.geom.Rectangle = drop.getBounds(drop);
               drop.x = -_viewBoxWidth * 0.5 - dropBounds.x * drop.scaleX;
               drop.y = -_viewBoxHeight * 0.5 - dropBounds.y * drop.scaleY;
               this.attachRemasterArt(drop);
               return;
            }
            drop.x = -_viewBoxWidth * 0.5;
            drop.y = -_viewBoxHeight * 0.5;
            this.attachRemasterArt(drop);
            return;
         }
         if(param4.bitmapData)
         {
            this.m_bmp = new Bitmap(param4.bitmapData);
         }
         else if(param4.sprite)
         {
            _loc5_ = param4.sprite;
            _loc6_ = new BitmapData(_loc5_.width,_loc5_.height,true,0);
            this.m_ownsBitmap = true;
            _loc6_.draw(_loc5_);
            this.m_bmp = new Bitmap(_loc6_);
         }
         this.m_bmp.x = -this.m_bmp.width * 0.5;
         this.m_bmp.y = -this.m_bmp.height * 0.5;
         _viewBoxWidth = this.m_bmp.width;
         _viewBoxHeight = this.m_bmp.height;
         _container.addChild(this.m_bmp);
         if(["RockProjectile","WaterBalloonProjectile","FirecrackerProjectile","VinylRecordProjectile","YoYoProjectile"].indexOf(param1.type) >= 0 && param4.sprite != null)
         {
            var artClass:Class = getDefinitionByName(getQualifiedClassName(param4.sprite)) as Class;
            var art:Sprite = new artClass() as Sprite;
            if(art is MovieClip)MovieClip(art).gotoAndStop(1);
            art.x = -this.m_bmp.width * 0.5;
            art.y = -this.m_bmp.height * 0.5;
            this.attachRemasterArt(art);
            this.m_bmp.visible = false;
         }
      }

      private function attachRemasterArt(art:Sprite) : void
      {
         this.m_remaster = new Sprite();
         this.m_remaster.mouseEnabled = false;
         this.m_remaster.mouseChildren = false;
         this.m_remaster.addChild(art);
         this.m_remaster.visible = false;
         GameComponents.instance.getComponent("GameScreen").effectsArtLayer.addChild(this.m_remaster);
      }
      
      private function createDroppingArt() : Sprite
      {
         var drop:Sprite = new Sprite();
         var shading:Matrix = new Matrix();
         shading.createGradientBox(8,17,0.28,0.5,0.5);
         drop.graphics.lineStyle(0.6,0x858C93,1,true);
         drop.graphics.beginGradientFill(GradientType.LINEAR,[0xE9EBEC,0xBBC1C6],[1,1],[35,255],shading);
         // Keep the three uneven tips and rounded base of the original drop.
         drop.graphics.moveTo(5.15,2.3);
         drop.graphics.curveTo(5.05,0.55,4.05,0.55);
         drop.graphics.curveTo(2.55,0.55,2.65,2.35);
         drop.graphics.curveTo(2.65,3.65,3.35,6.2);
         drop.graphics.curveTo(4.02,8.85,3.43,10.25);
         drop.graphics.curveTo(3.02,11.4,2.58,10.05);
         drop.graphics.curveTo(2.4,6.75,1.5,6.7);
         drop.graphics.curveTo(0.5,6.58,0.55,8.3);
         drop.graphics.curveTo(0.6,9.8,1.45,11.45);
         drop.graphics.curveTo(2.06,13.05,2.45,15.05);
         drop.graphics.curveTo(2.95,17.1,4.7,16.8);
         drop.graphics.curveTo(6.55,16.5,6.8,14.35);
         drop.graphics.curveTo(7,12.12,7.35,10.55);
         drop.graphics.curveTo(8.05,7.4,8.25,5.75);
         drop.graphics.curveTo(8.65,3.15,7.3,3.25);
         drop.graphics.curveTo(6.5,3.3,6.45,4.3);
         drop.graphics.curveTo(6.37,8.4,6.15,9.25);
         drop.graphics.curveTo(5.95,10.15,5.45,9.6);
         drop.graphics.curveTo(5.05,9,5.1,7.2);
         drop.graphics.lineTo(5.15,2.3);
         drop.graphics.endFill();
         drop.graphics.lineStyle(0.7,0xFFFFFF,0.65);
         drop.graphics.moveTo(3.47,2.13);
         drop.graphics.curveTo(3.44,3.55,3.95,5.28);
         return drop;
      }

      public static const DROPPING_SPLAT:String = "droppingSplat";

      public static function createDroppingSplat() : Sprite
      {
         var art:Sprite = new Sprite();
         var shade:Matrix = new Matrix();
         shade.createGradientBox(6,3,Math.PI/2,-3,-1.5);
         art.graphics.lineStyle(0.45,0x858C93);
         art.graphics.beginGradientFill(GradientType.LINEAR,[0xE9EBEC,0xBBC1C6],[1,1],[0,255],shade);
         art.graphics.moveTo(-3,0);
         art.graphics.curveTo(-3.4,-0.9,-1.7,-0.65);
         art.graphics.curveTo(-0.9,-0.45,-0.8,-1.2);
         art.graphics.curveTo(-0.5,-1.7,0.3,-1.35);
         art.graphics.curveTo(0.7,-0.8,1.45,-0.85);
         art.graphics.curveTo(3.2,-1.15,3.1,-0.1);
         art.graphics.curveTo(3,0.55,1.8,0.56);
         art.graphics.curveTo(1.1,0.55,0.75,1.15);
         art.graphics.curveTo(-0.1,1.65,-0.9,0.95);
         art.graphics.curveTo(-1.3,0.5,-2.25,0.55);
         art.graphics.curveTo(-3,0.55,-3,0);
         art.graphics.endFill();
         art.name = DROPPING_SPLAT;
         return art;
      }

      override public function update(param1:int) : void
      {
         super.update(param1);
         if(this.m_remaster == null)return;
         this.m_remaster.visible = _container.visible;
         this.m_remaster.x = _container.x + 106.6666667;
         this.m_remaster.y = _container.y;
         this.m_remaster.rotation = _container.rotation;
         this.m_remaster.scaleX = _container.scaleX;
         this.m_remaster.scaleY = _container.scaleY;
         this.m_remaster.alpha = _container.alpha;
      }

      override protected function draw() : void
      {
      }
      
      override protected function updateViewBox() : void
      {
         _viewBoxX = _entity.currentPos.x - _viewBoxWidth * 0.5;
         _viewBoxY = _entity.currentPos.y - _viewBoxHeight * 0.5;
      }
      
      override public function dispose() : void
      {
         if(this.m_remaster != null && this.m_remaster.parent != null)this.m_remaster.parent.removeChild(this.m_remaster);
         this.m_remaster = null;
         if(this.m_ownsBitmap && this.m_bmp != null && this.m_bmp.bitmapData != null)this.m_bmp.bitmapData.dispose();
         this.m_bmp = null;
         super.dispose();
      }
   }
}

