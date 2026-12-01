package com.getoffmyroof.screens
{
   import com.whatthefawk.screens.IScreenItem;
   import flash.text.TextField;
   import flash.text.TextFormat;
   import flash.display.Sprite;
   import flash.display.Bitmap;
   import flash.display.BitmapData;
   import flash.display.Loader;
   import flash.events.Event;
   import flash.geom.Point;
   import flash.geom.Rectangle;
   import flash.utils.ByteArray;
   import flash.geom.Matrix;
   import flash.events.MouseEvent;
   import com.getoffmyroof.ui.GameButton;
   import com.greensock.TweenMax;
   import com.greensock.easing.Quad;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol516")]
   public class LevelFailedScreen extends BaseLevelOverScreen
   {
      
      public var btn_main_menu:btn_main_menu_class;
      
      public var txt_time:TextField;
      
      public var btn_level_selection:btn_level_selection_class;
      
      public var btn_replay_level:btn_replay_level_class;
      
      public var txt_points:TextField;
      
      public var btn_play_more_xxx_games:btn_play_more_xxx_games_class;
      
      public var btn_buy_new_weapons:btn_buy_new_weapons_class;
      
      public var txt_combo:TextField;
      
      public function LevelFailedScreen(param1:IScreenItem = null)
      {
         super(param1);
         this.buildFailure();
      }

      private var animatedItems:Array=[];
      private var badgeBird:Sprite;
      private var badgeFeather:Sprite;
      private var badgeTime:Number=0;
      private static const ROOF_PERCH_Y:Number=5;

      override public function update(elapsed:int) : void
      {
         super.update(elapsed);
         this.badgeTime += elapsed/1000;
         var phase:Number=(this.badgeTime+2.8)%4.5;
         var hop:Number=phase<0.65 ? Math.sin(Math.PI*phase/0.65) : 0;
         this.badgeBird.y=ROOF_PERCH_Y-8*hop;
         this.badgeBird.rotation=-6*hop;
         var drift:Number=phase-0.18;
         this.badgeFeather.visible=drift>0 && drift<1.8;
         if(this.badgeFeather.visible)
         {
            this.badgeFeather.x=14+13*drift+3*Math.sin(drift*8);
            this.badgeFeather.y=-28+21*drift;
            this.badgeFeather.rotation=28*Math.sin(drift*7)+35*drift;
            this.badgeFeather.alpha=Math.min(1,drift*8,(1.8-drift)*3);
         }
      }

      private function roofOverrunBadge() : Sprite
      {
         var badge:Sprite=new Sprite();
         badge.mouseEnabled=false;badge.mouseChildren=false;
         var bird:Sprite=new Sprite();
         bird.y=ROOF_PERCH_Y;
         badge.addChild(bird);
         this.badgeBird=bird;
         this.loadBadgeArtwork(badge,bird);

         var feather:Sprite=new Sprite();
         feather.visible=false;
         feather.graphics.lineStyle(1,0x594A42);
         feather.graphics.beginFill(0xC9BDB0);
         feather.graphics.moveTo(-5,4);
         feather.graphics.curveTo(-6,-3,6,-5);
         feather.graphics.curveTo(6,3,-5,4);
         feather.graphics.endFill();
         feather.graphics.moveTo(-6,6);feather.graphics.lineTo(3,-2);
         badge.addChild(feather);
         this.badgeFeather=feather;
         return badge;
      }
      private function loadBadgeArtwork(badge:Sprite,bird:Sprite) : void
      {
         var encoded:String="__ROOF_OVERRUN_BASE64__";
         var alphabet:String="ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/";
         var bytes:ByteArray=new ByteArray();
         var value:uint=0;
         var bits:int=0;
         for(var i:int=0;i<encoded.length;i++)
         {
            var digit:int=alphabet.indexOf(encoded.charAt(i));
            if(digit<0)continue;
            value=(value<<6)|digit;
            bits+=6;
            if(bits>=8)
            {
               bits-=8;
               bytes.writeByte((value>>bits)&255);
            }
         }
         bytes.position=0;
         var loader:Loader=new Loader();
         loader.contentLoaderInfo.addEventListener(Event.COMPLETE,function(event:Event):void
         {
            var art:BitmapData=Bitmap(loader.content).bitmapData;
            var roofData:BitmapData=new BitmapData(224,224,true,0);
            roofData.copyPixels(art,new Rectangle(0,0,224,224),new Point());
            var roof:Bitmap=new Bitmap(roofData,"auto",true);
            roof.width=roof.height=106;
            roof.x=roof.y=-53;
            badge.addChildAt(roof,0);
            var birdData:BitmapData=new BitmapData(101,112,true,0);
            birdData.copyPixels(art,new Rectangle(224,0,101,112),new Point());
            var pigeon:Bitmap=new Bitmap(birdData,"auto",true);
            pigeon.scaleX=pigeon.scaleY=0.42;
            // Anchor the hop and tilt at the feet.
            pigeon.x=-28;pigeon.y=-46;
            bird.addChild(pigeon);
            loader.unload();
         });
         loader.loadBytes(bytes);
      }

      private function reveal(item:Sprite,delay:Number) : void {
         animatedItems.push(item);TweenMax.from(item,0.35,{"y":item.y+12,"alpha":0,"delay":delay,"ease":Quad.easeOut});
      }
      override public function dispose() : void {
         for each(var item:Sprite in animatedItems)TweenMax.killTweensOf(item);animatedItems=[];super.dispose();
      }
      private function resultText(parent:Sprite,value:String,px:Number,py:Number,w:Number,size:int,color:uint=0x3C210E) : TextField
      {
         var text:TextField=new TextField();
         text.defaultTextFormat=new TextFormat("Roof HUD",size,color,true,null,null,null,null,"center");
         text.embedFonts=true;text.antiAliasType="advanced";text.gridFitType="pixel";
         text.x=px;text.y=py;text.width=w;text.height=size+12;text.text=value;
         text.selectable=false;text.mouseEnabled=false;parent.addChild(text);return text;
      }

      private function resultPlate(panel:Sprite,w:Number,h:Number,wood:Boolean=false,state:int=0,primary:Boolean=false) : void
      {
         var matrix:Matrix=new Matrix();matrix.createGradientBox(w,h,Math.PI/2);
         panel.graphics.clear();panel.graphics.lineStyle(2.5,primary?0x8C251B:0x653713);
         var colors:Array=primary ? (state==2 ? [0xAA2920,0xAA2920] : [0xF05B43,0xC83226]) : wood?[0xEEA64F,0xBE712B]:state==1?[0xFFFAE9,0xFFE3A1]:state==2?[0xE9BC78,0xF6D399]:[0xFFF1D4,0xF6D29A];
         panel.graphics.beginGradientFill("linear",colors,[1,1],[0,255],matrix);
         panel.graphics.drawRoundRect(0,0,w,h,20);panel.graphics.endFill();
      }

      private function resultButton(parent:Sprite,title:String,px:Number,py:Number,w:Number,h:Number,handler:Function,primary:Boolean=false) : void
      {
         var button:Sprite=new GameButton();button.x=px;button.y=py;parent.addChild(button);
         this.resultPlate(button,w,h,false,0,primary);this.resultText(button,title,0,(h-28)/2,w,primary?24:18,primary?0xFFF4DF:0x3C210E);
         var self:LevelFailedScreen=this;
         button.addEventListener(MouseEvent.ROLL_OVER,function(e:MouseEvent):void{self.resultPlate(button,w,h,false,1,primary);});
         button.addEventListener(MouseEvent.ROLL_OUT,function(e:MouseEvent):void{self.resultPlate(button,w,h,false,0,primary);});
         button.addEventListener(MouseEvent.MOUSE_DOWN,function(e:MouseEvent):void{self.resultPlate(button,w,h,false,2,primary);});
         button.addEventListener(MouseEvent.MOUSE_UP,function(e:MouseEvent):void{self.resultPlate(button,w,h,false,1,primary);});
         button.addEventListener(MouseEvent.CLICK,handler,false,0,true);
         this.reveal(button,primary?0.65:0.8+(py-353)*0.003);
      }

      private function resultRow(layer:Sprite,title:String,field:TextField,py:Number) : void
      {
         var plate:Sprite=new Sprite();plate.x=352;plate.y=py;this.resultPlate(plate,310,39);layer.addChild(plate);
         var label:TextField=this.resultText(plate,title,8,7,165,17);
         label.setTextFormat(new TextFormat(null,null,null,null,null,null,null,null,"left"));
         plate.addChild(field);field.visible=true;field.x=174;field.y=3;field.width=126;field.height=34;
         var format:TextFormat=new TextFormat("Roof HUD",24,0x3C210E,true,null,null,null,null,"right");
         field.defaultTextFormat=format;field.setTextFormat(format);field.embedFonts=true;field.antiAliasType="advanced";field.gridFitType="pixel";field.filters=[];field.selectable=false;field.mouseEnabled=false;
         this.reveal(plate,0.25+(py-136)*0.003);
      }


      private function buildFailure() : void {
         stop();x=0;y=0;for(var i:int=0;i<numChildren;i++)getChildAt(i).visible=false;
         var layer:Sprite=new Sprite();addChild(layer);layer.graphics.beginFill(0x211A12,0.68);layer.graphics.drawRect(0,0,853.3333333,480);layer.graphics.endFill();
         var board:Sprite=new Sprite();board.x=146;board.y=35;this.resultPlate(board,560,410,true);layer.addChild(board);
         var header:Sprite=new Sprite();header.x=174;header.y=47;this.resultPlate(header,504,53);layer.addChild(header);this.resultText(header,"GAME OVER",0,5,504,30);this.reveal(header,0.05);
         this.resultText(layer,"One more try. Take back your roof!",174,103,504,17);
         var badge:Sprite=this.roofOverrunBadge();badge.x=256;badge.y=191;layer.addChild(badge);
         this.reveal(badge,0.2);
         this.resultText(layer,"ROOF OVERRUN",172,254,168,16);
         this.resultRow(layer,"Points",this.txt_points,136);this.resultRow(layer,"High Combo",this.txt_combo,184);this.resultRow(layer,"Time",this.txt_time,232);
         this.resultButton(layer,"TRY AGAIN",174,294,504,48,this.onReplayLevelClick,true);
         this.resultButton(layer,"Level Selection",174,353,246,34,this.onLevelSelectionClick);
         this.resultButton(layer,"Item Shop",432,353,246,34,this.onBuyNewWeaponsClick);
         this.resultButton(layer,"Main Menu",174,397,504,34,this.onMainMenuClick);
      }
   }
}
