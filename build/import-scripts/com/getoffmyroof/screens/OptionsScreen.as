package com.getoffmyroof.screens
{
   import com.bit101.components.HSlider;
   import com.bit101.components.Label;
   import com.getoffmyroof.engine.GameComponents;
   import com.whatthefawk.audio.AudioManager;
   import com.whatthefawk.audio.AudioTypes;
   import com.whatthefawk.screens.AScreen;
   import com.whatthefawk.screens.IScreenItem;
   import com.whatthefawk.screens.Root;
   import com.whatthefawk.screens.ScreenManager;
   import flash.events.Event;
   import flash.events.MouseEvent;
   
   import flash.display.Sprite;
   import flash.text.TextField;
   import flash.text.TextFormat;
   import flash.geom.Matrix;
   import com.getoffmyroof.ui.GameButton;
   import com.greensock.TweenMax;
   import com.greensock.easing.Quad;
   [Embed(source="/_assets/assets.swf", symbol="symbol238")]
   public class OptionsScreen extends AScreen
   {
      
      protected var _screenManager:ScreenManager;
      
      public var btn_close:btn_close_class;
      
      protected var _audioManager:AudioManager;
      
      public function OptionsScreen(param1:IScreenItem = null)
      {
         super(param1);
         this._audioManager = GameComponents.instance.getAudioManager();
         this._screenManager = GameComponents.instance.getScreenManager();
         x = Root.WIDTH / 2 - width / 2;
         y = Root.HEIGHT / 2 - height / 2;
         this.initButtons();
         this.buildOptions();
         this.createVolumeSliders();
      }
      
      private function pauseText(parent:Sprite,value:String,px:Number,py:Number,w:Number,size:int) : void
      {
         var text:TextField=new TextField();text.defaultTextFormat=new TextFormat("Roof HUD",size,0x3C210E,true,null,null,null,null,"center");
         text.embedFonts=true;text.antiAliasType="advanced";text.gridFitType="pixel";text.x=px;text.y=py;text.width=w;text.height=size+12;text.text=value;text.selectable=false;text.mouseEnabled=false;parent.addChild(text);
      }

      private function pausePlate(panel:Sprite,w:Number,h:Number,wood:Boolean=false,state:int=0) : void
      {
         var matrix:Matrix=new Matrix();matrix.createGradientBox(w,h,Math.PI/2);
         panel.graphics.clear();panel.graphics.lineStyle(2.5,0x653713);
         panel.graphics.beginGradientFill("linear",state==2?[0xE8AD47,0xF4C975]:state==1?[0xFFF6BD,0xF9C548]:wood?[0xEEA64F,0xBE712B]:[0xFFF1D4,0xF6D29A],[1,1],[0,255],matrix);
         panel.graphics.drawRoundRect(0,0,w,h,22);panel.graphics.endFill();panel.graphics.lineStyle(1.2,0xFFF5DA);panel.graphics.drawRoundRect(4,4,w-8,h-8,16);
      }

      private function buildOptions() : void {
         stop();x=0;y=0;for(var i:int=0;i<numChildren;i++)getChildAt(i).visible=false;
         graphics.beginFill(0x211A12,0.65);graphics.drawRect(0,0,853.333333,480);graphics.endFill();
         var board:Sprite=new Sprite();board.x=226.666667;board.y=37;this.pausePlate(board,400,406,true);addChild(board);
         var header:Sprite=new Sprite();header.x=250;header.y=53;this.pausePlate(header,354,51);addChild(header);this.pauseText(header,"OPTIONS",0,5,354,30);
         for(var r:int=0;r<4;r++){var row:Sprite=new Sprite();row.x=250;row.y=109+r*64;this.pausePlate(row,354,56);addChild(row);}
         var close:GameButton=new GameButton();close.x=290;close.y=382;this.pausePlate(close,274,42);this.pauseText(close,"DONE",0,5,274,23);addChild(close);close.addEventListener(MouseEvent.CLICK,this.onCloseClick,false,0,true);
         TweenMax.from(this,0.25,{"alpha":0,"ease":Quad.easeOut});
      }
      private var volumeRows:Array=[];
      private var activeVolume:Object;
      private function createVolumeSliders() : void {
         var titles:Array=["Master Volume","Music Volume","Sound Volume","Interface Volume"];
         var types:Array=[null,AudioTypes.MUSIC,AudioTypes.SOUND,AudioTypes.INTERFACE];
         for(var i:int=0;i<4;i++){
            var slider:Sprite=new Sprite();slider.x=278;slider.y=147+i*64;slider.buttonMode=true;slider.mouseChildren=false;addChild(slider);
            var fill:Sprite=new Sprite();slider.addChild(fill);var knob:Sprite=new Sprite();slider.addChild(knob);
            this.pauseText(this,titles[i],260,113+i*64,280,18);
            var percent:TextField=new TextField();percent.defaultTextFormat=new TextFormat("Roof HUD",16,0x653713,true,null,null,null,null,"right");percent.embedFonts=true;percent.antiAliasType="advanced";percent.width=60;percent.height=27;percent.x=535;percent.y=114+i*64;percent.mouseEnabled=false;addChild(percent);
            var value:Number=i==0?_audioManager.getSoundTransform().volume:_audioManager.getSoundTransform(types[i]).volume;
            var row:Object={slider:slider,fill:fill,knob:knob,label:percent,type:types[i],value:value,hover:false};volumeRows.push(row);this.paintVolume(row);
            slider.addEventListener(MouseEvent.MOUSE_DOWN,this.startVolumeDrag,false,0,true);
            slider.addEventListener(MouseEvent.ROLL_OVER,this.volumeHover,false,0,true);slider.addEventListener(MouseEvent.ROLL_OUT,this.volumeHover,false,0,true);
         }
      }
      private function paintVolume(row:Object) : void {
         var slider:Sprite=row.slider;slider.graphics.clear();slider.graphics.beginFill(0,0);slider.graphics.drawRect(-13,-15,310,30);slider.graphics.endFill();slider.graphics.lineStyle(1.5,0x653713);slider.graphics.beginFill(0x81502D);slider.graphics.drawRoundRect(0,-6,296,12,12);slider.graphics.endFill();
         var fill:Sprite=row.fill;fill.graphics.clear();if(row.value>0){fill.graphics.beginFill(0xF6BD3C);fill.graphics.drawRoundRect(2,-4,Math.max(2,292*row.value),8,8);fill.graphics.endFill();}
         var knob:Sprite=row.knob;knob.x=296*row.value;knob.graphics.clear();knob.graphics.lineStyle(2,0x653713);knob.graphics.beginFill(row.hover?0xFFF6BD:0xFFF0D0);knob.graphics.drawCircle(0,0,row.hover?10:9);knob.graphics.endFill();knob.graphics.lineStyle(1,0xD39A4B);knob.graphics.moveTo(-2,-4);knob.graphics.lineTo(-2,4);knob.graphics.moveTo(2,-4);knob.graphics.lineTo(2,4);row.label.text=Math.round(row.value*100)+"%";
      }
      private function volumeHover(event:MouseEvent) : void {for each(var row:Object in volumeRows)if(row.slider==event.currentTarget){row.hover=event.type==MouseEvent.ROLL_OVER;this.paintVolume(row);}}
      private function startVolumeDrag(event:MouseEvent) : void {
         for each(var row:Object in volumeRows)if(row.slider==event.currentTarget)activeVolume=row;
         if(stage!=null){stage.addEventListener(MouseEvent.MOUSE_MOVE,this.dragVolume,false,0,true);stage.addEventListener(MouseEvent.MOUSE_UP,this.stopVolumeDrag,false,0,true);}this.dragVolume(event);
      }
      private function dragVolume(event:MouseEvent) : void {
         if(activeVolume==null)return;activeVolume.value=Math.max(0,Math.min(1,activeVolume.slider.mouseX/296));
         if(activeVolume.type==null)_audioManager.volumeTo(activeVolume.value,0);else _audioManager.modifySoundTransform(activeVolume.type,activeVolume.value);
         this.paintVolume(activeVolume);
      }
      private function stopVolumeDrag(event:MouseEvent) : void {if(stage!=null){stage.removeEventListener(MouseEvent.MOUSE_MOVE,this.dragVolume);stage.removeEventListener(MouseEvent.MOUSE_UP,this.stopVolumeDrag);}activeVolume=null;}
      private function initVolumeControls() : void
      {
         var _loc1_:int = 290;
         var _loc2_:int = 137;
         var _loc3_:int = 64;
         var _loc4_:HSlider = new HSlider(this,_loc1_,_loc2_,this.onGlobalVolumeSlider);
         _loc4_.value = this._audioManager.getSoundTransform().volume * 100;
         var _loc5_:HSlider = new HSlider(this,_loc1_,_loc2_ + _loc3_,this.onMusicVolumeSlider);
         _loc5_.value = this._audioManager.getSoundTransform(AudioTypes.MUSIC).volume * 100;
         var _loc6_:HSlider = new HSlider(this,_loc1_,_loc2_ + _loc3_ * 2,this.onSoundVolumeSlider);
         _loc6_.value = this._audioManager.getSoundTransform(AudioTypes.SOUND).volume * 100;
         var _loc7_:HSlider = new HSlider(this,_loc1_,_loc2_ + _loc3_ * 3,this.onInterfaceVolumeSlider);
         _loc7_.value = this._audioManager.getSoundTransform(AudioTypes.INTERFACE).volume * 100;
         for each(var slider:HSlider in [_loc4_,_loc5_,_loc6_,_loc7_]){slider.width=135;slider.scaleX=2;slider.scaleY=2;}
         addChild(_loc4_);
         addChild(_loc5_);
         addChild(_loc6_);
         addChild(_loc7_);
         this.addVolumeLabels(_loc4_,"Master Volume");
         this.addVolumeLabels(_loc5_,"Music Volume");
         this.addVolumeLabels(_loc6_,"Sound Volume");
         this.addVolumeLabels(_loc7_,"Interface Volume");
      }
      
      private function onMusicVolumeSlider(param1:Event) : void
      {
         var _loc2_:HSlider = param1.target as HSlider;
         this._audioManager.modifySoundTransform(AudioTypes.MUSIC,_loc2_.value / 100);
      }
      
      override public function dispose() : void
      {
         this.stopVolumeDrag(null);
         TweenMax.killTweensOf(this);
         super.dispose();
         this._audioManager = null;
         this._screenManager = null;
      }
      
      private function onSoundVolumeSlider(param1:Event) : void
      {
         var _loc2_:HSlider = param1.target as HSlider;
         this._audioManager.modifySoundTransform(AudioTypes.SOUND,_loc2_.value / 100);
      }
      
      private function onCloseClick(param1:Event) : void
      {
         dispatchEvent(new Event(Event.CLOSE));
      }
      
      private function initButtons() : void
      {
         this.btn_close.addEventListener(MouseEvent.CLICK,this.onCloseClick,false,0,true);
      }
      
      private function addVolumeLabels(param1:HSlider, param2:String) : void
      {
         this.pauseText(this,param2,250,param1.y-27,354,18);
         this.pauseText(this,"0",260,param1.y-2,26,13);
         this.pauseText(this,"100",565,param1.y-2,38,13);
      }
      
      private function onInterfaceVolumeSlider(param1:Event) : void
      {
         var _loc2_:HSlider = param1.target as HSlider;
         this._audioManager.modifySoundTransform(AudioTypes.INTERFACE,_loc2_.value / 100);
      }
      
      private function onGlobalVolumeSlider(param1:Event) : void
      {
         var _loc2_:HSlider = param1.target as HSlider;
         this._audioManager.volumeTo(_loc2_.value / 100,0);
      }
   }
}

