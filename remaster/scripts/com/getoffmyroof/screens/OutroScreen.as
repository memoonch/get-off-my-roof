package com.getoffmyroof.screens
{
   import com.getoffmyroof.engine.GameComponents;
   import com.getoffmyroof.rendering.PigeonRenderer;
   import com.getoffmyroof.ui.GameButton;
   import com.whatthefawk.rendering.GameWorldRenderer;
   import com.whatthefawk.screens.AScreen;
   import com.whatthefawk.screens.IScreenItem;
   import flash.display.Bitmap;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.geom.Matrix;
   import flash.text.TextField;
   import flash.text.TextFormat;
   import flash.utils.getTimer;

   [Embed(source="/_assets/assets.swf", symbol="symbol464")]
   public class OutroScreen extends AScreen
   {
      public var background:MovieClip;

      private const WIDTH:Number=853.333333;
      private const HEIGHT:Number=480;
      private var scene:Sprite;
      private var homeowner:Sprite;
      private var victory:Sprite;
      private var comeback:Sprite;
      private var dusk:Sprite;
      private var birds:Array=[];
      private var lastUpdate:int;
      private var elapsed:Number=0;

      public function OutroScreen(parent:IScreenItem=null)
      {
         super(parent);
         stop();
         for(var i:int=0;i<numChildren;i++)getChildAt(i).visible=false;

         scene=new Sprite();
         var clip:Sprite=new Sprite();
         clip.graphics.beginFill(0x439BDA);
         clip.graphics.drawRect(0,0,WIDTH,HEIGHT);
         clip.graphics.endFill();
         addChild(clip);
         clip.addChild(scene);
         scene.addChild(GameWorldRenderer.createRemasterEnvironment());

         homeowner=new Sprite();
         addArt(homeowner,new fog.as3.FogDevPreloader_LogoSpin(),-100,-234,200,234);
         homeowner.x=226;
         homeowner.y=466;
         scene.addChild(homeowner);

         PigeonRenderer.prepareSharedSprites();
         for(i=0;i<7;i++)
         {
            var bird:Bitmap=new Bitmap(null,"auto",true);
            birds.push(bird);
            scene.addChild(bird);
         }

         dusk=new Sprite();
         dusk.graphics.beginFill(0x221B37,0.55);
         dusk.graphics.drawRect(0,0,WIDTH,HEIGHT);
         dusk.graphics.endFill();
         dusk.mouseEnabled=false;
         addChild(dusk);

         victory=card("Victory!","You got all the pigeons off your roof!",16);
         comeback=card("We'll Be Back!","Or... you just really pissed them off...",325);

         var exitButton:GameButton=new GameButton();
         exitButton.x=669;
         exitButton.y=439;
         plate(exitButton,170,32,false);
         label(exitButton,"Main Menu",0,4,170,17,0x3C210E);
         exitButton.addEventListener(MouseEvent.CLICK,finish);
         addChild(exitButton);

         lastUpdate=getTimer();
         animate(null);
         addEventListener(Event.ENTER_FRAME,animate);
      }

      private function addArt(parent:Sprite,art:Sprite,x:Number,y:Number,w:Number,h:Number) : void
      {
         var scale:Number=Math.min(w/art.width,h/art.height);
         art.scaleX=art.scaleY=scale;
         art.x=x+(w-art.width)/2;
         art.y=y+(h-art.height)/2;
         art.mouseEnabled=false;
         art.mouseChildren=false;
         parent.addChild(art);
      }

      private function card(title:String,subtitle:String,y:Number) : Sprite
      {
         var panel:Sprite=new Sprite();
         panel.x=(WIDTH-548)/2;
         panel.y=y;
         panel.mouseEnabled=false;
         panel.mouseChildren=false;
         plate(panel,548,103,true);
         label(panel,title,12,7,524,38,0x3C210E);
         label(panel,subtitle,12,61,524,20,0x3C210E);
         addChild(panel);
         return panel;
      }

      private function plate(panel:Sprite,w:Number,h:Number,large:Boolean) : void
      {
         var matrix:Matrix=new Matrix();
         matrix.createGradientBox(w,h,Math.PI/2);
         panel.graphics.lineStyle(large?3:2,0x653713);
         panel.graphics.beginGradientFill("linear",large?[0xFFF2D3,0xEFB765]:[0xFFF0D1,0xF6D29A],[1,1],[0,255],matrix);
         panel.graphics.drawRoundRect(0,0,w,h,large?26:16);
         panel.graphics.endFill();
      }

      private function label(panel:Sprite,value:String,x:Number,y:Number,w:Number,size:int,color:uint) : void
      {
         var text:TextField=new TextField();
         text.defaultTextFormat=new TextFormat("Roof HUD",size,color,true,null,null,null,null,"center");
         text.embedFonts=true;
         text.antiAliasType="advanced";
         text.selectable=false;
         text.mouseEnabled=false;
         text.x=x;
         text.y=y;
         text.width=w;
         text.height=size+12;
         text.text=value;
         panel.addChild(text);
      }

      private function ease(value:Number) : Number
      {
         var t:Number=Math.max(0,Math.min(1,value));
         return t*t*(3-2*t);
      }

      private function animate(event:Event) : void
      {
         var now:int=getTimer();
         elapsed+=Math.min(70,now-lastUpdate)/1000;
         lastUpdate=now;
         var retreat:Number=ease((elapsed-6.5)/2.5);
         var approach:Number=ease(elapsed/9);
         scene.scaleX=scene.scaleY=1+approach*0.035;
         scene.x=(1-scene.scaleX)*WIDTH/2;
         scene.y=(1-scene.scaleY)*HEIGHT;
         homeowner.x=226-84*retreat;
         homeowner.rotation=-8*retreat;
         homeowner.y=466-2.5*Math.sin(elapsed*3)+4*retreat;
         dusk.alpha=ease((elapsed-6)/2.2)*0.72;
         victory.alpha=ease(elapsed/0.7)*(1-ease((elapsed-6.2)/0.65));
         victory.y=16-14*(1-victory.alpha);
         comeback.alpha=ease((elapsed-9.1)/0.55)*(1-ease((elapsed-17.1)/0.8));
         comeback.y=325+18*(1-comeback.alpha);

         for(var i:int=0;i<birds.length;i++)
         {
            var bird:Bitmap=birds[i];
            var flight:Number=(elapsed-6.3-i*0.31)/4.7;
            bird.visible=flight>=0 && flight<=1;
            if(bird.visible)
            {
               bird.bitmapData=PigeonRenderer.sharedFlightFrame(int(elapsed*25)+i*2);
               var scale:Number=0.23+0.14*flight;
               bird.scaleX=-scale;
               bird.scaleY=scale;
               bird.x=WIDTH+126-(WIDTH+230)*flight;
               bird.y=58+i%3*43+Math.sin(flight*7+i)*22+flight*42;
            }
         }
         if(elapsed>=18)finish(null);
      }

      private function finish(event:MouseEvent) : void
      {
         removeEventListener(Event.ENTER_FRAME,animate);
         GameComponents.instance.getScreenManager().setScreen("MainScreen");
      }

      override public function dispose() : void
      {
         removeEventListener(Event.ENTER_FRAME,animate);
         super.dispose();
      }
   }
}
