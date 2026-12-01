package com.getoffmyroof.screens
{
   import com.getoffmyroof.rewards.LevelRewards;
   import com.greensock.TweenMax;
   import com.greensock.easing.Quad;
   import com.whatthefawk.screens.IScreenItem;
   import flash.display.MovieClip;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import flash.text.TextFormat;
   import flash.display.Sprite;
   import flash.geom.Matrix;
   import flash.utils.getTimer;
   import com.getoffmyroof.ui.GameButton;
   import com.getoffmyroof.rendering.PlayerUIRenderer;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol510")]
   public class LevelPassedScreen extends BaseLevelOverScreen
   {
      
      public var btn_main_menu:btn_main_menu_class;
      
      public var silver_medal:MovieClip;
      
      public var star_medal:MovieClip;
      
      public var bronze_medal:MovieClip;
      
      public var btn_play_more_xxx_games:btn_play_more_xxx_games_class;
      
      public var txt_points:TextField;
      
      public var btn_buy_new_weapons:btn_buy_new_weapons_class;
      
      public var gold_medal:MovieClip;
      
      public var btn_continue:btn_continue_class;
      
      public var btn_level_selection:btn_level_selection_class;
      
      public var btn_replay_level:btn_replay_level_class;
      
      protected var _lastLevelID:String = "level025";
      
      public var no_medal:MovieClip;
      
      public var btn_next_level:btn_next_level_class;
      
      public var txt_time:TextField;
      
      public var txt_combo:TextField;
      private var revealItems:Array=[];
      private var resultAge:Number=0;
      private var resultTick:int=0;
      private var animatedAward:Sprite;
      private var medalShine:Sprite;
      private var nextPulse:Sprite;
      private var medalSparkles:Array=[];

      private function reveal(item:Sprite,delay:Number) : void
      {
         revealItems.push({item:item,y:item.y,delay:delay});item.alpha=0;item.y+=14;
      }

      private function animateResults(event:Event) : void
      {
         var now:int=getTimer();resultAge+=Math.min(50,Math.max(0,now-resultTick))/1000;resultTick=now;
         for each(var entry:Object in revealItems)
         {
            var progress:Number=Math.max(0,Math.min(1,(resultAge-entry.delay)/0.38));
            entry.item.alpha=progress;entry.item.y=entry.y+14*(1-progress)*(1-progress);
         }
         var pop:Number=Math.max(0,Math.min(1,(resultAge-0.3)/0.65));
         var back:Number=pop-1;var scale:Number=0.35+0.65*(1+2.70158*back*back*back+1.70158*back*back);
         animatedAward.alpha=pop;animatedAward.scaleX=animatedAward.scaleY=scale;
         animatedAward.rotation=pop<1?-12*(1-pop):Math.sin((resultAge-0.95)*1.4)*1.2;
         var sweep:Number=(resultAge-1.1)%4.5;
         medalShine.visible=resultAge>1.1 && sweep<0.85;
         medalShine.x=-80+160*sweep/0.85;
         for(var i:int=0;i<medalSparkles.length;i++)
         {
            var sparkle:Sprite=medalSparkles[i];
            sparkle.alpha=pop*Math.pow(Math.max(0,Math.sin(resultAge*2.4+i*1.7)),6)*0.85;
         }
         if(nextPulse!=null)nextPulse.alpha=isFinishedTallyingPoints?0.25+0.45*(0.5+0.5*Math.sin(resultAge*2.3)):0;
      }
      
      public function LevelPassedScreen(param1:IScreenItem = null)
      {
         super(param1);
         var _loc2_:LevelRewards = _playerController.rewards.lastLevelRewards;
         var _loc3_:int = _loc2_.medal;
         if(_loc3_ == LevelRewards.GOLD_STAR_MEDAL)
         {
            this.star_medal.alpha = 1;
         }
         else if(_loc3_ == LevelRewards.GOLD_MEDAL)
         {
            this.gold_medal.alpha = 1;
         }
         else if(_loc3_ == LevelRewards.SILVER_MEDAL)
         {
            this.silver_medal.alpha = 1;
         }
         else if(_loc3_ == LevelRewards.BRONZE_MEDAL)
         {
            this.bronze_medal.alpha = 1;
         }
         else if(_loc3_ == LevelRewards.NO_MEDAL)
         {
            this.no_medal.alpha = 1;
         }
         this.buildResults(_loc3_);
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
         panel.graphics.clear();panel.graphics.lineStyle(2.5,primary?0x355C1B:0x653713);
         var colors:Array=primary ? (state==2 ? [0x426F21,0x426F21] : [0x83BC45,0x528B29]) : wood?[0xEEA64F,0xBE712B]:state==1?[0xFFFAE9,0xFFE3A1]:state==2?[0xE9BC78,0xF6D399]:[0xFFF1D4,0xF6D29A];
         panel.graphics.beginGradientFill("linear",colors,[1,1],[0,255],matrix);
         panel.graphics.drawRoundRect(0,0,w,h,20);panel.graphics.endFill();
      }

      private function resultButton(parent:Sprite,title:String,px:Number,py:Number,w:Number,h:Number,handler:Function,primary:Boolean=false) : void
      {
         var button:Sprite=new GameButton();button.x=px;button.y=py;parent.addChild(button);
         this.resultPlate(button,w,h,false,0,primary);this.resultText(button,title,0,(h-28)/2,w,primary?24:18,primary?0xFFF4DF:0x3C210E);
         var self:LevelPassedScreen=this;
         button.addEventListener(MouseEvent.ROLL_OVER,function(e:MouseEvent):void{self.resultPlate(button,w,h,false,1,primary);});
         button.addEventListener(MouseEvent.ROLL_OUT,function(e:MouseEvent):void{self.resultPlate(button,w,h,false,0,primary);});
         button.addEventListener(MouseEvent.MOUSE_DOWN,function(e:MouseEvent):void{self.resultPlate(button,w,h,false,2,primary);});
         button.addEventListener(MouseEvent.MOUSE_UP,function(e:MouseEvent):void{self.resultPlate(button,w,h,false,1,primary);});
         button.addEventListener(MouseEvent.CLICK,handler,false,0,true);
         if(primary){nextPulse=new Sprite();nextPulse.mouseEnabled=false;nextPulse.graphics.lineStyle(2.5,0xA7D36C);nextPulse.graphics.drawRoundRect(0,0,w,h,22);nextPulse.alpha=0;button.addChild(nextPulse);}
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

      private function buildResults(medal:int) : void
      {
         stop();x=0;y=0;
         for(var i:int=0;i<numChildren;i++)getChildAt(i).visible=false;
         var layer:Sprite=new Sprite();addChild(layer);
         layer.graphics.beginFill(0x211A12,0.68);layer.graphics.drawRect(0,0,853.3333333,480);layer.graphics.endFill();
         var board:Sprite=new Sprite();board.x=146;board.y=35;this.resultPlate(board,560,410,true);layer.addChild(board);
         var header:Sprite=new Sprite();header.x=174;header.y=47;this.resultPlate(header,504,53);layer.addChild(header);
         this.resultText(header,"LEVEL COMPLETE",0,5,504,30);
         this.reveal(header,0.05);
         this.resultText(layer,"Day "+int(_gameLevelManager.currentLevel.id.substr(5))+" cleared!",174,103,504,17);
         var award:Sprite=new Sprite();award.x=256;award.y=183;layer.addChild(award);
         award.graphics.lineStyle(2,0x653713);award.graphics.beginFill(0xC75032);
         award.graphics.moveTo(-29,18);award.graphics.lineTo(-40,66);award.graphics.lineTo(-17,55);award.graphics.lineTo(0,70);award.graphics.lineTo(15,25);award.graphics.endFill();
         award.graphics.beginFill(0xDB6440);award.graphics.moveTo(2,20);award.graphics.lineTo(16,69);award.graphics.lineTo(29,54);award.graphics.lineTo(47,62);award.graphics.lineTo(31,16);award.graphics.endFill();
         var metal:uint=medal==LevelRewards.SILVER_MEDAL?0xC4CFD2:medal==LevelRewards.BRONZE_MEDAL?0xCE9559:medal==LevelRewards.NO_MEDAL?0xD1B58B:0xF6C343;
         award.graphics.beginFill(metal);award.graphics.drawCircle(0,0,47);award.graphics.endFill();award.graphics.lineStyle(2,0xFFF2B0);award.graphics.drawCircle(0,0,39);
         var star:Sprite=new Sprite();star.graphics.lineStyle(2,0x874413);star.graphics.beginFill(0xFFDB54);
         for(var point:int=0;point<=10;point++){var angle:Number=-Math.PI/2+point*Math.PI/5;var radius:Number=point%2==0?28:14;var sx:Number=Math.cos(angle)*radius;var sy:Number=Math.sin(angle)*radius;if(point==0)star.graphics.moveTo(sx,sy);else star.graphics.lineTo(sx,sy);}
         star.graphics.endFill();award.addChild(star);
         this.animatedAward=award;
         var shineMask:Sprite=new Sprite();shineMask.graphics.beginFill(0);shineMask.graphics.drawCircle(0,0,43);shineMask.graphics.endFill();award.addChild(shineMask);
         medalShine=new Sprite();medalShine.mouseEnabled=false;medalShine.graphics.beginFill(0xFFFFFF,0.33);medalShine.graphics.moveTo(-21,-48);medalShine.graphics.lineTo(-3,-48);medalShine.graphics.lineTo(29,48);medalShine.graphics.lineTo(11,48);medalShine.graphics.endFill();award.addChild(medalShine);medalShine.mask=shineMask;
         for(var s:int=0;s<6;s++){var sparkle:Sprite=new Sprite();sparkle.mouseEnabled=false;var a:Number=s*Math.PI/3;sparkle.x=Math.cos(a)*60;sparkle.y=Math.sin(a)*54;sparkle.graphics.beginFill(0xFFF9C6);sparkle.graphics.moveTo(0,-5);sparkle.graphics.lineTo(1.5,-1.5);sparkle.graphics.lineTo(5,0);sparkle.graphics.lineTo(1.5,1.5);sparkle.graphics.lineTo(0,5);sparkle.graphics.lineTo(-1.5,1.5);sparkle.graphics.lineTo(-5,0);sparkle.graphics.lineTo(-1.5,-1.5);sparkle.graphics.endFill();award.addChild(sparkle);medalSparkles.push(sparkle);}
         var names:Array=["","GOLD STAR!","GOLD MEDAL","SILVER MEDAL","BRONZE MEDAL","DAY CLEARED"];
         this.resultText(layer,names[medal],172,257,168,17);
         this.resultRow(layer,"Points",this.txt_points,136);
         this.resultRow(layer,"High Combo",this.txt_combo,184);
         this.resultRow(layer,"Time",this.txt_time,232);
         this.resultButton(layer,_gameLevelManager.currentLevel.id==this._lastLevelID?"CONTINUE":"NEXT LEVEL",174,294,504,48,_gameLevelManager.currentLevel.id==this._lastLevelID?this.onContinueClick:this.onNextLevelClick,true);
         this.resultButton(layer,"Replay Level",174,353,246,34,this.onReplayLevelClick);
         this.resultButton(layer,"Level Selection",432,353,246,34,this.onLevelSelectionClick);
         this.resultButton(layer,"Item Shop",174,397,246,34,this.onBuyNewWeaponsClick);
         this.resultButton(layer,"Main Menu",432,397,246,34,this.onMainMenuClick);
         resultTick=getTimer();this.animateResults(null);addEventListener(Event.ENTER_FRAME,this.animateResults,false,0,true);
      }
      
      private function onNextLevel() : void
      {
         gameLevelManager.loadSelectedGameLevel();
         gameLevelManager.startLevelCountdown();
         dispatchEvent(new Event(Event.CLOSE));
      }
      
      private function onContinueClick(param1:Event) : void
      {
         if(!isFinishedTallyingPoints)
         {
            return;
         }
         TweenMax.to(this,0.5,{
            "alpha":0,
            "ease":Quad.easeOut,
            "onComplete":this.onContinue
         });
      }
      
      override protected function initButtons(param1:*) : void
      {
         super.initButtons(param1);
         if(_gameLevelManager.currentLevel.id == this._lastLevelID)
         {
            this.btn_next_level.visible = false;
            this.btn_continue.addEventListener(MouseEvent.CLICK,this.onContinueClick,false,0,true);
         }
         else
         {
            this.btn_continue.visible = false;
            this.btn_next_level.addEventListener(MouseEvent.CLICK,this.onNextLevelClick,false,0,true);
         }
      }
      
      override public function dispose() : void
      {
         removeEventListener(Event.ENTER_FRAME,this.animateResults);revealItems=[];medalSparkles=[];animatedAward=null;medalShine=null;nextPulse=null;
         super.dispose();
         this.btn_continue.removeEventListener(MouseEvent.CLICK,this.onContinueClick);
         this.btn_next_level.removeEventListener(MouseEvent.CLICK,this.onNextLevelClick);
      }
      
      private function onContinue() : void
      {
         _screenManager.setScreen("OutroScreen");
         dispatchEvent(new Event(Event.CLOSE));
      }
      
      private function onNextLevelClick(param1:Event) : void
      {
         if(!isFinishedTallyingPoints)
         {
            return;
         }
         TweenMax.to(this,0.5,{
            "alpha":0,
            "ease":Quad.easeOut,
            "onComplete":this.onNextLevel
         });
      }
   }
}

