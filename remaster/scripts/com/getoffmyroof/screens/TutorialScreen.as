package com.getoffmyroof.screens
{
   import SWFStats.Log;
   import com.getoffmyroof.controllers.PlayerController;
   import com.getoffmyroof.engine.GameComponents;
   import com.getoffmyroof.ui.GameButton;
   import com.whatthefawk.screens.AScreen;
   import com.whatthefawk.screens.IScreenItem;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.geom.Matrix;
   import flash.text.TextField;
   import flash.text.TextFormat;

   [Embed(source="/_assets/assets.swf", symbol="symbol329")]
   public class TutorialScreen extends AScreen
   {
      public var btn_skip:btn_skip_class;
      public var btn_back:btn_back_class;
      public var btn_close:btn_close_class;
      public var btn_next:btn_next_class;

      private var player:PlayerController;
      private var panel:Sprite;
      private var page:int=0;

      private const titles:Array=["Controls","Defend your roof","Heal and upgrade"];
      private const lessons:Array=[
         [["A / D","Move left or right"],["Space","Jump"],["W","Swing your melee weapon"],["Left click","Throw toward the cursor"],["1 / 2","Select a projectile"],["P","Pause the game"]],
         [["Left click","Knock pigeons off the roof with projectiles"],["Space + W","Jump and swing at low-flying pigeons"],["A / D","Dodge falling droppings. They only hit your head."]],
         [["Q","Use a wetnap to clean yourself off"],["Points","Earn points by eliminating pigeons"],["Item Shop","Spend points on melee weapons and projectiles"]]
      ];

      public function TutorialScreen(parent:IScreenItem=null)
      {
         super(parent);
         stop();
         for(var i:int=0;i<numChildren;i++)getChildAt(i).visible=false;
         player=GameComponents.instance.getComponent("PlayerController");
         if(player.hasSeenTutorial)Log.CustomMetric("Reviewed Tutorial","Tutorial");

         graphics.beginFill(0x211A12,0.68);
         graphics.drawRect(0,0,853.333333,480);
         graphics.endFill();
         showPage();
      }

      private function showPage() : void
      {
         if(panel!=null)removeChild(panel);
         panel=new Sprite();
         panel.x=106;
         panel.y=34;
         addChild(panel);
         plate(panel,641,412,0xEEA64F,0xBE712B);

         label(panel,"Tutorial",24,13,430,30,"left");
         label(panel,(page+1)+" / "+titles.length,512,22,100,17,"right");
         label(panel,titles[page],24,58,590,21,"left");

         var rows:Array=lessons[page];
         var step:int=rows.length==6?43:72;
         var height:int=rows.length==6?38:57;
         for(var i:int=0;i<rows.length;i++)
         {
            var row:Sprite=new Sprite();
            row.x=24;
            row.y=96+i*step;
            panel.addChild(row);
            plate(row,593,height,0xFFF1D4,0xF6D29A);

            var key:Sprite=new Sprite();
            key.x=8;
            key.y=(height-28)/2;
            row.addChild(key);
            plate(key,108,28,0xFDE0A0,0xE5AE55);
            label(key,rows[i][0],0,2,108,15,"center");
            label(row,rows[i][1],132,(height-24)/2,451,16,"left");
         }

         if(page>0)button("Back",24,357,114,onBack);
         if(page<titles.length-1)
         {
            button("Skip",264,357,113,onSkipClick);
            button("Next",503,357,114,onNext);
         }
         else button("Done",503,357,114,onCloseClick);
      }

      private function plate(surface:Sprite,w:Number,h:Number,top:uint,bottom:uint) : void
      {
         var matrix:Matrix=new Matrix();
         matrix.createGradientBox(w,h,Math.PI/2);
         surface.graphics.clear();
         surface.graphics.lineStyle(2,0x653713);
         surface.graphics.beginGradientFill("linear",[top,bottom],[1,1],[0,255],matrix);
         surface.graphics.drawRoundRect(0,0,w,h,15);
         surface.graphics.endFill();
      }

      private function label(surface:Sprite,value:String,x:Number,y:Number,w:Number,size:int,align:String) : void
      {
         var field:TextField=new TextField();
         field.defaultTextFormat=new TextFormat("Roof HUD",size,0x3C210E,true,null,null,null,null,align);
         field.embedFonts=true;
         field.antiAliasType="advanced";
         field.selectable=false;
         field.mouseEnabled=false;
         field.x=x;
         field.y=y;
         field.width=w;
         field.height=size+10;
         field.text=value;
         surface.addChild(field);
      }

      private function button(value:String,x:Number,y:Number,w:Number,handler:Function) : void
      {
         var control:GameButton=new GameButton();
         control.x=x;
         control.y=y;
         plate(control,w,34,0xFFF1D4,0xF6D29A);
         label(control,value,0,4,w,18,"center");
         control.addEventListener(MouseEvent.ROLL_OVER,function(event:MouseEvent):void{plate(control,w,34,0xFFF5BF,0xF9C548);});
         control.addEventListener(MouseEvent.ROLL_OUT,function(event:MouseEvent):void{plate(control,w,34,0xFFF1D4,0xF6D29A);});
         control.addEventListener(MouseEvent.CLICK,handler);
         panel.addChild(control);
      }

      private function onBack(event:Event) : void
      {
         page--;
         showPage();
      }

      private function onNext(event:Event) : void
      {
         page++;
         showPage();
      }

      private function onCloseClick(event:Event) : void
      {
         if(!player.hasSeenTutorial)Log.CustomMetric("Completed Tutorial","Tutorial");
         player.hasSeenTutorial=true;
         dispatchEvent(new Event(Event.CLOSE));
      }

      private function onSkipClick(event:Event) : void
      {
         if(!player.hasSeenTutorial)Log.CustomMetric("Skipped Tutorial","Tutorial");
         dispatchEvent(new Event(Event.CLOSE));
      }

      override public function dispose() : void
      {
         player=null;
         super.dispose();
      }
   }
}
