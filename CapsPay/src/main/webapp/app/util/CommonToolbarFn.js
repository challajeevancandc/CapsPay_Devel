/**
 * This mixin is used to provide the common toolbar functionality in detail pages  like clear,save,duplicate,refresh,delete 
 *@author kshahu
 */

Ext.define('CapsPay.util.CommonToolbarFn',{
	 extend: 'Ext.Mixin',
	 onTbClearBtnClick:function(btn){ //common code is used to reset the any form
		 //getting form object
		 var form=this.getObj(btn,'form');
		//reset the form field
		form.reset();
	 },
	 onTbSaveBtnClick:function(btn){
		//code to save record(create/update operation)
		 this.submitForm(btn,'create','Saving...',"Save successfully.");
		 
	 },
	 onTbDeleteBtnClick:function(btn){
		//code to delete record
		 this.submitForm(btn,'delete','Deleting...',"Delete successfully.");
	 },
	 onTbDuplicateBtnClick:function(btn){
		 Ext.Msg.alert('Duplicate','Duplicate');
	 },
	 onTbRefreshBtnClick:function(btn){ //common code to refresh the grid list
		 //getting grid object
		 var grid=this.getObj(btn,'grid');
		 //getting form object
		 var formObj=this.getObj(btn,'form');
		 //resetting the form on refresh button click
		 formObj.reset();
		 // clearing the store of grid
		 grid.getStore().removeAll();
		 //reload the store of grid
		 grid.getStore().reload();
	 },
	 getObj:function(btn,objType){
		 //get current active tab item
		  var activeTabItem=btn.up('tabpanel').getActiveTab();
		  var objXtype="";
		 //get xtype of object in detail  page
		  if(objType=='form'){
			  objXtype= activeTabItem.formObjXtype;
		  }
		  else if(objType=='grid'){
			  objXtype= activeTabItem.gridObjXtype;
		  }
		  //get object by using xtype
		  var obj=activeTabItem.down(objXtype);
		  return obj;
	 },
	 submitForm:function(tbBtn,operation,operationMsg,successMsg){
		
		 //getting grid object
		 var grid=this.getObj(tbBtn,'grid');
		 //get form object
		 var form= this.getObj(tbBtn,'form');
		 //get model of grid store
		 var model=grid.getStore().getModel().create();
		 if(operation=='delete'){
			 model.set('IsDeleted',1);
		 }
		 //setting the model values
		 model.set(form.getValues());
		
		 form.submit({
			// waitMsg: operationMsg,
			// clientValidation: true,
			 params:model,
			 url:form.url,
			 success:function(form1,action){
				 /*
				 try {
	                 Ext.Msg.alert('Status', successMsg);
	                 //after performing create/update/delete operation reload grid
	                 grid.getStore().reload();
	             }
	             catch (ex) {
	                 Ext.Msg.alert('Status', 'Exception: ' + ex.Message);
	
	             }*/
			 },
			 failure:function(form1,action){
				 /*
				 if (action.failureType === Ext.form.action.Action.CLIENT_INVALID) {
	                 Ext.Msg.alert('CLIENT_INVALID', 'Something has been missed. Please check and try again.');
	             }
	             if (action.failureType === Ext.form.action.Action.CONNECT_FAILURE) {
	                 Ext.Msg.alert('CONNECT_FAILURE', 'Status: ' + action.response.status + ': ' + action.response.statusText);
	             }
	             if (action.failureType === Ext.form.action.Action.SERVER_INVALID) {
	                 Ext.Msg.alert('SERVER_INVALID', action.result.message);
	             }*/
			 }
		 });
	 }
});