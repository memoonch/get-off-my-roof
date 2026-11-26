package com.getoffmyroof.screens
{
   import com.getoffmyroof.controllers.PlayerController;
   import com.getoffmyroof.engine.GameComponents;
   import com.getoffmyroof.inventory.Inventory;
   import com.getoffmyroof.inventory.Item;
   import com.getoffmyroof.rendering.PlayerUIRenderer;
   import com.getoffmyroof.rewards.PlayerRewards;
   import com.getoffmyroof.save.SaveLoadManager;
   import com.getoffmyroof.shop.ShopEvent;
   import com.getoffmyroof.ui.ItemBox;
   import com.getoffmyroof.ui.dialog.Dialog;
   import com.getoffmyroof.ui.dialog.DialogEvent;
   import com.whatthefawk.audio.AudioManager;
   import com.whatthefawk.screens.AScreen;
   import com.whatthefawk.screens.IScreenItem;
   import com.whatthefawk.screens.ScreenManager;
   import com.whatthefawk.ui.Scrollbar;
   import flash.display.MovieClip;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   
   import flash.display.Sprite;
   import flash.text.TextFormat;
   import flash.geom.Matrix;
   import flash.geom.Rectangle;
   import com.getoffmyroof.assets.Assets;
   import com.getoffmyroof.ui.GameButton;
   import com.greensock.TweenMax;
   import com.greensock.easing.Quad;
   [Embed(source="/_assets/assets.swf", symbol="symbol666")]
   public class ItemShopScreen extends AScreen
   {
      
      public var btn_main_menu:btn_main_menu_class;
      
      public var item_shop_scrollbar:Scrollbar;
      
      public var item_shop_area:MovieClip;
      
      private var m_screenManager:ScreenManager;
      
      private var m_audioManager:AudioManager;
      
      private var m_saveLoadManager:SaveLoadManager;
      
      public var item_shop_content:MovieClip;
      
      private var m_itemToBePurchased:Item;
      
      public var txt_points:TextField;
      
      private var m_globalInventory:Inventory;
      
      public var item_shop_mask:MovieClip;
      
      private var m_playerController:PlayerController;
      
      public function ItemShopScreen(param1:IScreenItem = null)
      {
         super(param1);
         this.m_audioManager = GameComponents.instance.getAudioManager();
         this.m_screenManager = GameComponents.instance.getScreenManager();
         this.m_playerController = GameComponents.instance.getComponent("PlayerController");
         this.m_globalInventory = GameComponents.instance.getComponent("GlobalInventory");
         this.m_saveLoadManager = GameComponents.instance.getComponent("SaveLoadManager");
         if(!this.m_audioManager.isPlaying("MenuMusic"))
         {
            this.m_audioManager.play("MenuMusic",100,1,0,"MenuMusic");
         }
         this.initButtons();
         this.initItemShop();
      }
      
      private function initButtons() : void
      {
         this.btn_main_menu.addEventListener(MouseEvent.CLICK,this.onMainMenuClick,false,0,true);
      }
      
      private function onBuyItem(param1:ShopEvent) : void
      {
         var _loc2_:Dialog = null;
         this.m_itemToBePurchased = param1.data.item;
         var _loc3_:int = this.m_itemToBePurchased.value;
         var _loc4_:PlayerRewards = this.m_playerController.rewards;
         if(_loc4_.hasPoints(_loc3_))
         {
            _loc2_ = new Dialog(Dialog.YES_NO,"Are you sure you wish to get the " + this.m_itemToBePurchased.name + " for " + this.m_itemToBePurchased.value + " points?");
            _loc2_.addEventListener(DialogEvent.CLICKED,this.onBuyItemDialogClick,false,0,true);
         }
         else
         {
            _loc2_ = new Dialog(Dialog.OK,"You do not have enough points to unlock " + this.m_itemToBePurchased.name);
         }
         addChild(_loc2_);
      }
      
      override public function dispose() : void
      {
         this.m_audioManager = null;
         this.m_screenManager = null;
         this.m_playerController = null;
         this.m_globalInventory = null;
         this.m_saveLoadManager = null;
         this.m_itemToBePurchased = null;
         getChildByName("btn_main_menu").removeEventListener(MouseEvent.CLICK,this.onMainMenuClick);
         super.dispose();
      }
      
      private function pauseText(parent:Sprite,value:String,px:Number,py:Number,w:Number,size:int) : TextField
      {
         var text:TextField=new TextField();text.defaultTextFormat=new TextFormat("Roof HUD",size,0x3C210E,true,null,null,null,null,"center");
         text.embedFonts=true;text.antiAliasType="advanced";text.gridFitType="pixel";text.x=px;text.y=py;text.width=w;text.height=size+12;text.text=value;text.selectable=false;text.mouseEnabled=false;parent.addChild(text);
         return text;
      }

      private function priceLabel(parent:Sprite,value:int,x:Number,y:Number,width:Number,size:int) : void
      {
         var coinSize:Number = size + 4;
         var label:TextField = this.pauseText(parent,formatPoints(value),x,y,width,size);
         var textWidth:Number = Math.ceil(label.textWidth) + 4;
         var coin:Sprite = PlayerUIRenderer.makePointsCoin(coinSize);
         coin.x = x + (width - coinSize - textWidth - 3) / 2;
         coin.y = y + 1;
         label.x = coin.x + coinSize + 3;
         label.width = textWidth;
         parent.addChild(coin);
      }

      private function pausePlate(panel:Sprite,w:Number,h:Number,wood:Boolean=false,state:int=0) : void
      {
         var matrix:Matrix=new Matrix();matrix.createGradientBox(w,h,Math.PI/2);
         panel.graphics.clear();panel.graphics.lineStyle(2.5,0x653713);
         panel.graphics.beginGradientFill("linear",state==2?[0xE8AD47,0xF4C975]:state==1?[0xFFF6BD,0xF9C548]:wood?[0xEEA64F,0xBE712B]:[0xFFF1D4,0xF6D29A],[1,1],[0,255],matrix);
         panel.graphics.drawRoundRect(0,0,w,h,22);panel.graphics.endFill();
      }

      private var shopSkin:Sprite;
      private var preview:Sprite;
      private var chosen:Item;
      private var category:String="all";
      private var page:int=0;
      private var filtered:Array=[];
      private function shopButton(parent:Sprite,title:String,px:Number,py:Number,w:Number,h:Number,handler:Function) : GameButton {
         var button:GameButton=new GameButton();button.x=px;button.y=py;this.pausePlate(button,w,h);
         var label:TextField=this.pauseText(button,title,0,0,w,17);
         label.y=Math.round((h-label.textHeight-4)/2);
         parent.addChild(button);button.addEventListener(MouseEvent.CLICK,handler);return button;
      }
      private function shopIcon(parent:Sprite,item:Item,px:Number,py:Number,w:Number,h:Number) : void {
         if(!Assets[item.icon])return;var icon:Sprite=new Assets[item.icon]();var bounds:Rectangle=icon.getBounds(icon);var scale:Number=Math.min(w/Math.max(1,bounds.width),h/Math.max(1,bounds.height));icon.scaleX=icon.scaleY=scale;icon.x=px+(w-bounds.width*scale)/2-bounds.x*scale;icon.y=py+(h-bounds.height*scale)/2-bounds.y*scale;icon.mouseEnabled=false;parent.addChild(icon);
      }
      private function formatPoints(value:int) : String {var result:String=String(value);var out:String="";while(result.length>3){out=","+result.substr(result.length-3)+out;result=result.substr(0,result.length-3);}return result+out;}
      private function categoryButton(title:String,kind:String,px:Number,w:Number) : void {var tab:GameButton=this.shopButton(shopSkin,title,px,57,w,29,this.tabHandler(kind));if(category==kind)this.pausePlate(tab,w,29,false,1);}
      private function tabHandler(kind:String) : Function {var self:ItemShopScreen=this;return function(e:MouseEvent):void{self.category=kind;self.chosen=null;self.page=0;self.initItemShop();};}
      private function selectionHandler(item:Item) : Function {var self:ItemShopScreen=this;return function(e:MouseEvent):void{self.chosen=item;self.initItemShop();};}
      private function initItemShop() : void {
         stop();x=0;y=0;if(shopSkin!=null)removeChild(shopSkin);else for(var hide:int=0;hide<numChildren;hide++)getChildAt(hide).visible=false;
         shopSkin=new Sprite();addChild(shopSkin);
         var bg:Sprite=new fog.as3.FogDevPreloader_LogoStill();bg.width=853.333333;bg.height=480;bg.mouseEnabled=false;shopSkin.addChild(bg);
         var board:Sprite=new Sprite();board.x=12;board.y=12;this.pausePlate(board,829,462,true);shopSkin.addChild(board);
         this.pauseText(shopSkin,"THE TOOL SHED",25,17,490,29);var wallet:Sprite=new Sprite();wallet.x=536;wallet.y=22;this.pausePlate(wallet,292,43);shopSkin.addChild(wallet);this.priceLabel(wallet,m_playerController.rewards.totalPoints,0,5,292,22);
         this.categoryButton("All","all",26,150);this.categoryButton("Melee","melee",186,150);this.categoryButton("Projectiles","projectile",346,166);
         filtered=[];for each(var item:Item in m_globalInventory.items)if(category=="all" || item.type==category)filtered.push(item);
         if(chosen==null && filtered.length>0)chosen=filtered[0];
         var pageCount:int=Math.ceil(filtered.length/9);
         page=Math.max(0,Math.min(page,pageCount-1));
         for(var i:int=page*9;i<Math.min(filtered.length,page*9+9);i++){
            item=filtered[i];var n:int=i-page*9;var card:GameButton=this.shopButton(shopSkin,"",26+(n%3)*164,96+int(n/3)*101,156,94,this.selectionHandler(item));
            this.pauseText(card,item.name,3,3,150,14);this.shopIcon(card,item,10,22,136,47);
            var owned:Boolean=m_playerController.inventory.hasItem(item.id);
            if(owned)this.pauseText(card,m_playerController.equipment.isEquipped(item.id)?"EQUIPPED":"OWNED",2,68,152,14);
            else this.priceLabel(card,item.value,2,68,152,14);
            if(owned){var badge:Sprite=new Sprite();badge.x=12;badge.y=77;card.addChild(badge);if(m_playerController.equipment.isEquipped(item.id)){badge.graphics.lineStyle(1,0x653713);badge.graphics.beginFill(0xF6C343);badge.graphics.drawCircle(0,0,7);badge.graphics.endFill();badge.graphics.lineStyle(2,0x653713);badge.graphics.moveTo(-4,0);badge.graphics.lineTo(-1,3);badge.graphics.lineTo(4,-3);}else{badge.graphics.lineStyle(2.5,0x527E32);badge.graphics.moveTo(-4,0);badge.graphics.lineTo(-1,3);badge.graphics.lineTo(5,-4);}}
            if(chosen!=null && chosen.id==item.id){card.graphics.lineStyle(3.5,0xC88A0E);card.graphics.drawRoundRect(1,1,154,92,18);}
            else if(owned){card.graphics.lineStyle(2,0x61813A);card.graphics.drawRoundRect(2,2,152,90,18);}
         }
         if(pageCount>1)
         {
            if(page>0)this.shopButton(shopSkin,"<",26,407,50,29,this.previousPage);
            this.pauseText(shopSkin,"Page "+(page+1)+" / "+pageCount,80,407,378,16);
            if(page+1<pageCount)this.shopButton(shopSkin,">",462,407,50,29,this.nextPage);
         }
         this.shopButton(shopSkin,"Main Menu",322,440,209,26,this.onMainMenuClick);
         if(chosen==null && filtered.length>0)chosen=filtered[0];this.showPreview();
      }
      private function previousPage(e:MouseEvent) : void {page--;this.initItemShop();}
      private function nextPage(e:MouseEvent) : void {page++;this.initItemShop();}
      private function showPreview() : void {
         if(preview!=null && preview.parent!=null)preview.parent.removeChild(preview);preview=new Sprite();preview.x=536;preview.y=81;this.pausePlate(preview,292,349);shopSkin.addChild(preview);if(chosen==null)return;
         this.pauseText(preview,chosen.name,10,11,272,23);this.shopIcon(preview,chosen,35,52,222,85);
         var info:TextField=new TextField();info.defaultTextFormat=new TextFormat("Roof HUD",15,0x3C210E,true,null,null,null,null,"center");info.embedFonts=true;info.antiAliasType="advanced";info.multiline=true;info.wordWrap=true;info.x=18;info.y=146;info.width=256;info.height=87;info.htmlText=chosen.info;for(var descriptionSize:int=15;descriptionSize>=11 && info.textHeight>81;descriptionSize--){info.setTextFormat(new TextFormat("Roof HUD",descriptionSize,0x3C210E,true,null,null,null,null,"center"));}info.mouseEnabled=false;preview.addChild(info);
         var details:Array=[];if(chosen.damage!="")details.push("Damage: "+chosen.damage);if(chosen.reach!="")details.push("Reach: "+chosen.reach);if(chosen.explosionDamage!="")details.push("Blast: "+chosen.explosionDamage);if(chosen.direction!="")details.push("Direction: "+chosen.direction);
         for(var statIndex:int=0;statIndex<Math.min(4,details.length);statIndex++){
            var stat:Sprite=new Sprite();stat.x=16+(statIndex%2)*133;stat.y=235+int(statIndex/2)*24;
            this.pausePlate(stat,125,19);preview.addChild(stat);
            var statLabel:TextField=this.pauseText(stat,String(details[statIndex]),0,0,125,11);
            statLabel.y=Math.round((19-statLabel.textHeight-4)/2);
         }
         var owned:Boolean=m_playerController.inventory.hasItem(chosen.id);
         if(owned)this.pauseText(preview,"Already in your collection",12,285,268,14);
         else this.priceLabel(preview,chosen.value,12,285,268,14);
         var affordable:Boolean=m_playerController.rewards.hasPoints(chosen.value);var action:GameButton=this.shopButton(preview,owned?"Equip in Player Setup":affordable?"BUY WEAPON":"CAN'T AFFORD",20,310,252,31,this.previewAction);if(!owned && !affordable){action.isEnabled=false;action.mouseEnabled=false;action.alpha=0.55;}
         TweenMax.from(preview,0.2,{"alpha":0,"ease":Quad.easeOut});
      }
      private function previewAction(e:MouseEvent) : void {if(chosen==null)return;if(m_playerController.inventory.hasItem(chosen.id)){m_screenManager.setScreen("PlayerSetupScreen");return;}this.onBuyItem(new ShopEvent(ShopEvent.BUY,{"item":chosen}));}
      private function onBuyItemDialogClick(param1:DialogEvent) : void
      {
         var _loc5_:Inventory = null;
         var _loc2_:int = this.m_itemToBePurchased.value;
         var _loc3_:PlayerRewards = this.m_playerController.rewards;
         var _loc4_:String = param1.data.button;
         if(_loc4_ == "yes")
         {
            _loc3_.usePoints(_loc2_);
            _loc5_ = this.m_playerController.inventory;
            _loc5_.addItem(this.m_itemToBePurchased);
            this.initItemShop();
            this.m_saveLoadManager.save("local",this.m_playerController.getValueObject());
         }
         else
         {
            this.m_itemToBePurchased = null;
         }
      }
      
      private function onMainMenuClick(param1:Event) : void
      {
         this.m_screenManager.setScreen("MainScreen");
      }
   }
}

