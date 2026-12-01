package com.getoffmyroof.screens
{
   import com.getoffmyroof.engine.GameComponents;
   import com.getoffmyroof.ui.dialog.Dialog;
   import com.getoffmyroof.ui.dialog.DialogEvent;
   import com.whatthefawk.screens.AScreen;
   import com.whatthefawk.screens.IScreenItem;
   import com.whatthefawk.screens.Root;
   import com.whatthefawk.screens.ScreenManager;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import fog.as3.FogDevAPI;
   import flash.display.Sprite;
   import flash.text.TextField;
   import flash.text.TextFormat;
   import flash.geom.Matrix;
   import flash.filters.DropShadowFilter;
   import com.getoffmyroof.ui.GameButton;
   import com.greensock.TweenMax;
   import com.greensock.easing.Quad;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol345")]
   public class PauseScreen extends AScreen
   {
      
      public var btn_main_menu:btn_main_menu_class;
      
      private var m_screenManager:ScreenManager;
      
      public var btn_play_more_xxx_games:btn_play_more_xxx_games_class;
      
      public var btn_buy_new_weapons:btn_buy_new_weapons_class;
      
      public var btn_return_to_game:btn_return_to_game_class;
      
      public var btn_level_selection:btn_level_selection_class;
      
      public var btn_replay_level:btn_replay_level_class;
      
      public var btn_options:btn_options_class;
      private var pausePanel:Sprite;
      private var animatedButtons:Array=[];
      
      public function PauseScreen(param1:IScreenItem = null)
      {
         super(param1);
         this.m_screenManager = GameComponents.instance.getScreenManager();
         x = Root.WIDTH / 2 - width / 2;
         y = Root.HEIGHT / 2 - height / 2;
         this.initButtons();
         this.buildPause();
      }

      private function pauseText(parent:Sprite,value:String,px:Number,py:Number,w:Number,size:int,color:uint=0x3C210E) : void
      {
         var text:TextField=new TextField();text.defaultTextFormat=new TextFormat("Roof HUD",size,color,true,null,null,null,null,"center");
         text.embedFonts=true;text.antiAliasType="advanced";text.gridFitType="pixel";text.x=px;text.y=py;text.width=w;text.height=size+12;text.text=value;text.selectable=false;text.mouseEnabled=false;parent.addChild(text);
      }

      private function pausePlate(panel:Sprite,w:Number,h:Number,wood:Boolean=false,state:int=0,primary:Boolean=false) : void
      {
         var matrix:Matrix=new Matrix();matrix.createGradientBox(w,h,Math.PI/2);
         panel.graphics.clear();panel.graphics.lineStyle(2.5,primary?0x194E78:0x653713);
         panel.graphics.beginGradientFill("linear",primary ? (state==2 ? [0x205E8C,0x205E8C] : [0x4DA9D8,0x2675AA]) : state==2?[0xE8AD47,0xF4C975]:state==1?[0xFFF6BD,0xF9C548]:wood?[0xEEA64F,0xBE712B]:[0xFFF1D4,0xF6D29A],[1,1],[0,255],matrix);
         panel.graphics.drawRoundRect(0,0,w,h,22);panel.graphics.endFill();
      }

      private function buttonFeedback(button:Sprite,px:Number,py:Number,w:Number,h:Number,primary:Boolean,state:int) : void
      {
         TweenMax.killTweensOf(button);button.alpha=1;
         var scale:Number=state==1?1.04:state==2?0.98:1;
         this.pausePlate(button,w,h,false,state,primary);
         button.filters=state==1?[new DropShadowFilter(4,90,0x61300F,0.4,5,5,1)]:[];
         TweenMax.to(button,0.14,{"scaleX":scale,"scaleY":scale,"x":px-w*(scale-1)/2,"y":py-h*(scale-1)/2+(state==2?1:0),"ease":Quad.easeOut});
      }

      private function pauseButton(title:String,px:Number,py:Number,w:Number,h:Number,handler:Function,primary:Boolean=false) : void
      {
         var button:Sprite=new GameButton();button.x=px;button.y=py;pausePanel.addChild(button);
         GameButton(button).feedbackEnabled=false;
         this.pausePlate(button,w,h,false,0,primary);this.pauseText(button,title,0,(h-28)/2,w,primary?25:18,primary?0xFFF4DF:0x3C210E);
         var self:PauseScreen=this;
         button.addEventListener(MouseEvent.ROLL_OVER,function(e:MouseEvent):void{self.buttonFeedback(button,px,py,w,h,primary,1);});
         button.addEventListener(MouseEvent.ROLL_OUT,function(e:MouseEvent):void{self.buttonFeedback(button,px,py,w,h,primary,0);});
         button.addEventListener(MouseEvent.MOUSE_DOWN,function(e:MouseEvent):void{self.buttonFeedback(button,px,py,w,h,primary,2);});
         button.addEventListener(MouseEvent.MOUSE_UP,function(e:MouseEvent):void{self.buttonFeedback(button,px,py,w,h,primary,1);});
         button.addEventListener(MouseEvent.CLICK,handler,false,0,true);animatedButtons.push(button);
         TweenMax.from(button,0.3,{"y":py+9,"alpha":0,"delay":0.12+animatedButtons.length*0.045,"ease":Quad.easeOut});
      }

      private function buildPause() : void
      {
         stop();x=0;y=0;for(var i:int=0;i<numChildren;i++)getChildAt(i).visible=false;
         graphics.beginFill(0x211A12,0.65);graphics.drawRect(0,0,853.3333333,480);graphics.endFill();
         pausePanel=new Sprite();pausePanel.x=226.6666667;pausePanel.y=60;addChild(pausePanel);this.pausePlate(pausePanel,400,360,true);
         var header:Sprite=new Sprite();header.x=28;header.y=18;this.pausePlate(header,344,56);pausePanel.addChild(header);
         this.pauseText(header,"PAUSED",0,6,344,32);
         this.pauseText(pausePanel,"Take a breather. Your roof can wait.",18,81,364,16);
         this.pauseButton("RESUME",28,112,344,50,this.onReturnToGameClick,true);
         this.pauseButton("Restart Level",28,174,166,38,this.onReplayLevelClick);
         this.pauseButton("Level Selection",206,174,166,38,this.onLevelSelectClick);
         this.pauseButton("Item Shop",28,224,166,38,this.onBuyNewWeaponsClick);
         this.pauseButton("Options",206,224,166,38,this.onOptionsClick);
         this.pauseButton("Main Menu",28,274,344,38,this.onMainMenuClick);
         this.pauseText(pausePanel,"Press P to resume",28,325,344,14);
         TweenMax.from(pausePanel,0.35,{"y":78,"alpha":0,"ease":Quad.easeOut});
      }
      
      private function onLevelSelectClick(param1:Event) : void
      {
         var _loc2_:* = new Dialog(Dialog.YES_NO,"Are you sure you wish to exit this level?");
         _loc2_.addEventListener(DialogEvent.CLICKED,this.onLevelSelectDialogClick,false,0,true);
         parent.addChild(_loc2_);
         this.visible = false;
      }
      
      private function onReplayLevelDialogClick(param1:DialogEvent) : void
      {
         var _loc2_:String = param1.data.button;
         if(_loc2_ == "yes")
         {
            this.m_screenManager.setScreen("GameScreen");
         }
         else
         {
            this.visible = true;
         }
      }
      
      private function onBuyNewWeaponsClick(param1:Event) : void
      {
         var _loc2_:* = new Dialog(Dialog.YES_NO,"Are you sure you wish to exit this level?");
         _loc2_.addEventListener(DialogEvent.CLICKED,this.onBuyNewWeaponsDialogClick,false,0,true);
         parent.addChild(_loc2_);
         this.visible = false;
      }
      
      private function onReturnToGameClick(param1:Event) : void
      {
         dispatchEvent(new Event(Event.CLOSE));
      }
      
      private function onOptionsClick(param1:Event) : void
      {
         this.m_screenManager.addChildScreen("OptionsScreen",parentScreen);
         parentScreen.getChildScreen("OptionsScreen").addEventListener(Event.CLOSE,this.onOptionsScreenClose,false,0,true);
         this.visible = false;
      }
      
      private function initButtons() : void
      {
         this.btn_return_to_game.addEventListener(MouseEvent.CLICK,this.onReturnToGameClick,false,0,true);
         this.btn_replay_level.addEventListener(MouseEvent.CLICK,this.onReplayLevelClick,false,0,true);
         this.btn_level_selection.addEventListener(MouseEvent.CLICK,this.onLevelSelectClick,false,0,true);
         this.btn_buy_new_weapons.addEventListener(MouseEvent.CLICK,this.onBuyNewWeaponsClick,false,0,true);
         this.btn_options.addEventListener(MouseEvent.CLICK,this.onOptionsClick,false,0,true);
         this.btn_main_menu.addEventListener(MouseEvent.CLICK,this.onMainMenuClick,false,0,true);
         this.btn_play_more_xxx_games.addEventListener(MouseEvent.CLICK,this.onPlayMoreGamesClick,false,0,true);
      }
      
      private function onPlayMoreGamesClick(param1:Event) : void
      {
         var _loc2_:FogDevAPI = GameComponents.instance.getComponent("FogAPI");
         _loc2_.Tracking.GotoURL("http://www.freeonlinegames.com/tag/Arcade_Games");
      }
      
      private function onLevelSelectDialogClick(param1:DialogEvent) : void
      {
         var _loc2_:String = param1.data.button;
         if(_loc2_ == "yes")
         {
            this.m_screenManager.setScreen("LevelSelectScreen");
         }
         else
         {
            this.visible = true;
         }
      }
      
      private function onMainMenuClick(param1:Event) : void
      {
         var _loc2_:* = new Dialog(Dialog.YES_NO,"Are you sure you wish to exit this level?");
         _loc2_.addEventListener(DialogEvent.CLICKED,this.onMainMenuDialogClick,false,0,true);
         parent.addChild(_loc2_);
         this.visible = false;
      }
      
      private function onBuyNewWeaponsDialogClick(param1:DialogEvent) : void
      {
         var _loc2_:String = param1.data.button;
         if(_loc2_ == "yes")
         {
            this.m_screenManager.setScreen("ItemShopScreen");
         }
         else
         {
            this.visible = true;
         }
      }
      
      override public function dispose() : void
      {
         TweenMax.killTweensOf(pausePanel);for each(var button:Sprite in animatedButtons)TweenMax.killTweensOf(button);animatedButtons=[];pausePanel=null;
         super.dispose();
         this.m_screenManager = null;
         this.btn_return_to_game.removeEventListener(MouseEvent.CLICK,this.onReturnToGameClick);
         this.btn_replay_level.removeEventListener(MouseEvent.CLICK,this.onReplayLevelClick);
         this.btn_level_selection.removeEventListener(MouseEvent.CLICK,this.onLevelSelectClick);
         this.btn_buy_new_weapons.removeEventListener(MouseEvent.CLICK,this.onBuyNewWeaponsClick);
         this.btn_options.removeEventListener(MouseEvent.CLICK,this.onOptionsClick);
         this.btn_main_menu.removeEventListener(MouseEvent.CLICK,this.onMainMenuClick);
         this.btn_play_more_xxx_games.removeEventListener(MouseEvent.CLICK,this.onPlayMoreGamesClick);
      }
      
      private function onMainMenuDialogClick(param1:DialogEvent) : void
      {
         var _loc2_:String = param1.data.button;
         if(_loc2_ == "yes")
         {
            this.m_screenManager.setScreen("MainScreen");
         }
         else
         {
            this.visible = true;
         }
      }
      
      private function onOptionsScreenClose(param1:Event) : void
      {
         parentScreen.getChildScreen("OptionsScreen").removeEventListener(Event.CLOSE,this.onOptionsScreenClose);
         this.m_screenManager.removeChildScreen("OptionsScreen",parentScreen);
         this.visible = true;
      }
      
      private function onReplayLevelClick(param1:Event) : void
      {
         var _loc2_:* = new Dialog(Dialog.YES_NO,"Are you sure you wish to replay this level?");
         _loc2_.addEventListener(DialogEvent.CLICKED,this.onReplayLevelDialogClick,false,0,true);
         parent.addChild(_loc2_);
         this.visible = false;
      }
   }
}

