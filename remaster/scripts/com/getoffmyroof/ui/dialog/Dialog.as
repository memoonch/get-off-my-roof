package com.getoffmyroof.ui.dialog
{
   import flash.display.MovieClip;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   
   import flash.display.Sprite;
   import flash.text.TextField;
   import flash.text.TextFormat;
   import flash.geom.Matrix;
   import com.getoffmyroof.ui.GameButton;
   import com.greensock.TweenMax;
   import com.greensock.easing.Quad;
   [Embed(source="/_assets/assets.swf", symbol="symbol702")]
   public class Dialog extends MovieClip
   {
      
      public static const YES_NO:String = "yes_no";
      
      public static const OK:String = "ok";
      
      public var btn_no:btn_no_class;
      
      public var btn_yes:btn_yes_class;
      
      protected var _text:TextField;
      
      public var text:TextField;
      
      protected var _eventListeners:Array = [];
      
      protected var _type:String;
      
      public var btn_ok:btn_ok_class;
      
      public function Dialog(param1:String, param2:String)
      {
         super();
         this._text = this.text;
         this._text.text = param2;
         this._type = param1;
         this.buildDialog(param2);
         if(this._type == Dialog.YES_NO)
         {
            this.btn_no.addEventListener(MouseEvent.CLICK,this.onClickNo,false,0,true);
            this.btn_yes.addEventListener(MouseEvent.CLICK,this.onClickYes,false,0,true);
            this.btn_ok.alpha = 0;
            this.btn_ok.visible = false;
         }
         else
         {
            if(this._type != Dialog.OK)
            {
               throw new Error("<Dialog> Invalid dialog type.");
            }
            this.btn_ok.addEventListener(MouseEvent.CLICK,this.onClickOk,false,0,true);
            this.btn_no.alpha = 0;
            this.btn_yes.alpha = 0;
            this.btn_no.visible = false;
            this.btn_yes.visible = false;
         }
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

      private function buildDialog(message:String) : void {
         stop();x=0;y=0;for(var i:int=0;i<numChildren;i++)getChildAt(i).visible=false;
         graphics.beginFill(0x211A12,0.7);graphics.drawRect(0,0,853.333333,480);graphics.endFill();
         var board:Sprite=new Sprite();board.x=206.666667;board.y=121;this.pausePlate(board,440,238,true);addChild(board);
         var header:Sprite=new Sprite();header.x=22;header.y=16;this.pausePlate(header,396,48);board.addChild(header);this.pauseText(header,this._type==YES_NO?"ARE YOU SURE?":"NOTICE",0,5,396,27);
         var body:TextField=new TextField();body.defaultTextFormat=new TextFormat("Roof HUD",20,0x3C210E,true,null,null,null,null,"center");body.embedFonts=true;body.antiAliasType="advanced";body.multiline=true;body.wordWrap=true;body.selectable=false;body.mouseEnabled=false;body.x=30;body.y=82;body.width=380;body.height=75;body.text=message;board.addChild(body);
         if(this._type==YES_NO){this.dialogAction(board,"NO",30,this.onClickNo);this.dialogAction(board,"YES",232,this.onClickYes);}else this.dialogAction(board,"OK",131,this.onClickOk);
         TweenMax.from(board,0.25,{"y":135,"alpha":0,"ease":Quad.easeOut});
      }
      private function dialogAction(board:Sprite,title:String,px:Number,handler:Function) : void {
         var button:GameButton=new GameButton();button.x=px;button.y=174;this.pausePlate(button,178,43);this.pauseText(button,title,0,5,178,23);board.addChild(button);button.addEventListener(MouseEvent.CLICK,handler,false,0,true);
      }
      private function onClickYes(param1:MouseEvent) : void
      {
         dispatchEvent(new DialogEvent(DialogEvent.CLICKED,{"button":"yes"}));
         this.close();
      }
      
      private function clearEvents() : void
      {
         var _loc1_:Object = null;
         if(this._eventListeners.length == 0)
         {
            return;
         }
         for each(_loc1_ in this._eventListeners)
         {
            removeEventListener(_loc1_.type,_loc1_.listener,_loc1_.useCapture);
         }
         this._eventListeners = null;
      }
      
      private function close() : void
      {
         this.clearEvents();
         if(parent!=null)parent.removeChild(this);
      }
      
      private function onClickNo(param1:MouseEvent) : void
      {
         dispatchEvent(new DialogEvent(DialogEvent.CLICKED,{"button":"no"}));
         this.close();
      }
      
      private function onClickOk(param1:MouseEvent) : void
      {
         dispatchEvent(new DialogEvent(DialogEvent.CLICKED,{"button":"ok"}));
         this.close();
      }
      
      override public function addEventListener(param1:String, param2:Function, param3:Boolean = false, param4:int = 0, param5:Boolean = false) : void
      {
         this._eventListeners.push({
            "type":param1,
            "listener":param2,
            "useCapture":param3
         });
         super.addEventListener(param1,param2,param3,param4,param5);
      }
   }
}

