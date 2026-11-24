package com.getoffmyroof.screens
{
   import com.whatthefawk.screens.IScreenItem;
   import flash.text.TextField;
   import flash.text.TextFormat;
   import flash.display.Sprite;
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
      private function reveal(item:Sprite,delay:Number) : void {
         animatedItems.push(item);TweenMax.from(item,0.35,{"y":item.y+12,"alpha":0,"delay":delay,"ease":Quad.easeOut});
      }
      override public function dispose() : void {
         for each(var item:Sprite in animatedItems)TweenMax.killTweensOf(item);animatedItems=[];super.dispose();
      }
      private function resultText(parent:Sprite,value:String,px:Number,py:Number,w:Number,size:int) : TextField
      {
         var text:TextField=new TextField();
         text.defaultTextFormat=new TextFormat("Roof HUD",size,0x3C210E,true,null,null,null,null,"center");
         text.embedFonts=true;text.antiAliasType="advanced";text.gridFitType="pixel";
         text.x=px;text.y=py;text.width=w;text.height=size+12;text.text=value;
         text.selectable=false;text.mouseEnabled=false;parent.addChild(text);return text;
      }

      private function resultPlate(panel:Sprite,w:Number,h:Number,wood:Boolean=false,state:int=0) : void
      {
         var matrix:Matrix=new Matrix();matrix.createGradientBox(w,h,Math.PI/2);
         panel.graphics.clear();panel.graphics.lineStyle(2.5,0x653713);
         var colors:Array=wood?[0xEEA64F,0xBE712B]:state==1?[0xFFFAE9,0xFFE3A1]:state==2?[0xE9BC78,0xF6D399]:[0xFFF1D4,0xF6D29A];
         panel.graphics.beginGradientFill("linear",colors,[1,1],[0,255],matrix);
         panel.graphics.drawRoundRect(0,0,w,h,20);panel.graphics.endFill();
         panel.graphics.lineStyle(1.2,0xFFF5DA);panel.graphics.drawRoundRect(4,4,w-8,h-8,15);
      }

      private function resultButton(parent:Sprite,title:String,px:Number,py:Number,w:Number,h:Number,handler:Function,primary:Boolean=false) : void
      {
         var button:Sprite=new GameButton();button.x=px;button.y=py;parent.addChild(button);
         this.resultPlate(button,w,h,primary);this.resultText(button,title,0,(h-28)/2,w,primary?24:18);
         var self:LevelFailedScreen=this;
         button.addEventListener(MouseEvent.ROLL_OVER,function(e:MouseEvent):void{self.resultPlate(button,w,h,primary,1);});
         button.addEventListener(MouseEvent.ROLL_OUT,function(e:MouseEvent):void{self.resultPlate(button,w,h,primary);});
         button.addEventListener(MouseEvent.MOUSE_DOWN,function(e:MouseEvent):void{self.resultPlate(button,w,h,false,2);});
         button.addEventListener(MouseEvent.MOUSE_UP,function(e:MouseEvent):void{self.resultPlate(button,w,h,primary,1);});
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
         var badge:Sprite=new Sprite();badge.x=256;badge.y=191;layer.addChild(badge);
         badge.graphics.lineStyle(3,0x653713);badge.graphics.beginFill(0xF7D799);badge.graphics.drawCircle(0,0,52);badge.graphics.endFill();
         badge.graphics.beginFill(0xCE7540);badge.graphics.drawRect(-29,-10,58,40);badge.graphics.endFill();badge.graphics.beginFill(0xA64F2C);badge.graphics.moveTo(-37,-10);badge.graphics.lineTo(0,-39);badge.graphics.lineTo(37,-10);badge.graphics.lineTo(-37,-10);badge.graphics.endFill();
         badge.graphics.beginFill(0x653713);badge.graphics.drawRect(-7,8,14,22);badge.graphics.endFill();badge.graphics.lineStyle(5,0xC34B31);badge.graphics.moveTo(-33,36);badge.graphics.lineTo(33,-36);this.reveal(badge,0.2);
         this.resultText(layer,"ROOF OVERRUN",172,254,168,16);
         this.resultRow(layer,"Points",this.txt_points,136);this.resultRow(layer,"High Combo",this.txt_combo,184);this.resultRow(layer,"Time",this.txt_time,232);
         this.resultButton(layer,"TRY AGAIN",174,294,504,48,this.onReplayLevelClick,true);
         this.resultButton(layer,"Level Selection",174,353,246,34,this.onLevelSelectionClick);
         this.resultButton(layer,"Item Shop",432,353,246,34,this.onBuyNewWeaponsClick);
         this.resultButton(layer,"Main Menu",174,397,504,34,this.onMainMenuClick);
      }
   }
}
