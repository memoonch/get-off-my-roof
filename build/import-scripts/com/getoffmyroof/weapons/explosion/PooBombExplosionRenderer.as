package com.getoffmyroof.weapons.explosion
{
   import com.getoffmyroof.engine.GameComponents;
   import com.whatthefawk.entity.GameCamera;
   import com.whatthefawk.rendering.AnimationRenderer;
   import com.whatthefawk.rendering.BitmapRenderer;
   import com.whatthefawk.weapons.explosion.ExplosionEvent;
   import flash.display.DisplayObjectContainer;
   import flash.display.Sprite;

   public class PooBombExplosionRenderer extends AnimationRenderer
   {
      private var explosion:PooBombExplosion;
      private var effect:Sprite;
      private var splash:Sprite;
      private var droplets:Array = [];
      private var elapsed:int;
      private var started:Boolean;

      public function PooBombExplosionRenderer(entity:PooBombExplosion, camera:GameCamera, layer:DisplayObjectContainer, data:Object)
      {
         super(entity,camera,layer,data);
         this.explosion = entity;
         this.isAnimationPlayerVisible = false;
         this.explosion.addEventListener(ExplosionEvent.EXPLODE,this.onExplode,false,0,true);
      }

      private function onExplode(event:ExplosionEvent) : void
      {
         this.started = true;
         this.effect = new Sprite();
         this.effect.visible = false;
         GameComponents.instance.getComponent("GameScreen").effectsArtLayer.addChild(this.effect);
         this.splash = BitmapRenderer.createDroppingSplat();
         this.effect.addChild(this.splash);

         for(var i:int = 0; i < 9; i++)
         {
            var drop:Sprite = new Sprite();
            var radius:Number = 3.4 + (i % 3) * 1.4;
            drop.graphics.lineStyle(1.15,0x858C93);
            drop.graphics.beginFill(i % 2 == 0 ? 0xF3F1ED : 0xD9DFE1);
            drop.graphics.moveTo(0,-radius * 1.7);
            drop.graphics.curveTo(radius,-radius * 0.4,radius,radius * 0.3);
            drop.graphics.curveTo(radius,radius * 1.3,0,radius * 1.3);
            drop.graphics.curveTo(-radius,radius * 1.3,-radius,radius * 0.3);
            drop.graphics.curveTo(-radius,-radius * 0.4,0,-radius * 1.7);
            drop.graphics.endFill();
            this.droplets.push(drop);
            this.effect.addChild(drop);
         }
      }

      override public function update(delta:int) : void
      {
         super.update(delta);
         if(!this.started)return;
         this.elapsed += delta;
         var time:Number = Math.min(1,this.elapsed / 1000);
         var air:Boolean = this.explosion.explodedInAir;
         this.effect.x = _container.x + 106.6666667;
         this.effect.y = _container.y;
         this.effect.visible = _container.visible;
         this.effect.alpha = Math.min(1,(1 - time) * 2.6);
         this.splash.scaleX = (air ? 3 : 6) * (0.35 + 0.65 * Math.min(1,time * 8));
         this.splash.scaleY = air ? 2.8 * (1 - time) : 3.6;
         for(var i:int = 0; i < this.droplets.length; i++)
         {
            var drop:Sprite = this.droplets[i];
            var spread:Number = (i - 4) / 4;
            var rise:Number = (air ? 22 : 76) - Math.abs(spread) * 22;
            drop.x = spread * (7 + (air ? 52 : 45) * time);
            drop.y = -(rise * time * (2.85 - 2.9 * time)) + (air ? (i % 3 - 1) * 22 * time : 0);
            drop.rotation = spread * (25 + 110 * time);
            drop.scaleX = drop.scaleY = 1 - time * 0.55;
         }
      }

      override public function dispose() : void
      {
         this.explosion.removeEventListener(ExplosionEvent.EXPLODE,this.onExplode);
         if(this.effect != null && this.effect.parent != null)this.effect.parent.removeChild(this.effect);
         this.effect = null;
         this.splash = null;
         this.droplets = null;
         this.explosion = null;
         super.dispose();
      }
   }
}
