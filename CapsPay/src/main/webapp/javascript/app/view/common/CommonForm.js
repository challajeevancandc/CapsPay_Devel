/**
 * this view/class is used to provide common functionality to any form like save,clear,delete,duplicate
 * just use xtype in page where you want to use this.it is also customizable  form
 * @author kshahu
 */

Ext.define('CapsPay.view.common.CommonForm',{
	extend:'Ext.form.Panel',
	//mixins:['CapsPay.util.CommonToolbarFn'],
	requires:['Ext.form.Panel','Ext.button.Button'],
	xtype:'commonform',
	/*buttons in toolbar*/
	isClearBtn:true,
	isSaveBtn:true,
	isDeleteBtn:true,
	isRefreshBtn:true,
	isDuplicateBtn:true,
	parentContainerOfToolBar:null,
	initComponent:function(){
		var me=this;
		var tbarItems=[];
		if(me.isClearBtn){
			tbarItems.push(
				{
					xtype:'button',
					text:'Clear',
					handler:'onTbClearBtnClick'
				}	
			);
		}
		if(me.isSaveBtn){
			tbarItems.push(
					{
						xtype:'button',
						text:'Save',
						iconCls:'save-icon',
						handler:'onTbSaveBtnClick'
					}	
				);
		}
		 if(me.isDeleteBtn){
			tbarItems.push(
					{
						xtype:'button',
						text:'Delete',
						iconCls:'delete-icon',
						disabled:true,
						handler:'onTbDeleteBtnClick'
					}	
				);
		}
		 if(me.isDuplicateBtn){
			tbarItems.push(
					{
						xtype:'button',
						text:'Duplicate',
						disabled:true,
						//iconCls:'save-icon',
						handler:'onTbDuplicateBtnClick'
					}	
				);
		}
		 if(me.isRefreshBtn){
			tbarItems.push(
					{
						xtype:'button',
						text:'Refresh',
						iconCls:'refresh-icon',
						handler:'onTbRefreshBtnClick'
					}	
				);
		}
		 me.dockedItems= [{
			    xtype: 'toolbar',
			    dock: 'top',
			    parentContainerOfToolBar:me.xtype,//this line is used to find the parent conatianer of toolbar like formpanel to submit the form
			    items: tbarItems
			}];
		
		me.callParent();
		
	}
	
});