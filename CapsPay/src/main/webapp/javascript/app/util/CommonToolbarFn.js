/**
 * This mixin is used to provide the common toolbar functionality in detail pages  like clear,save,duplicate,refresh,delete 
 *@author kshahu
 */

Ext.define('CapsPay.util.CommonToolbarFn',{
	 extend: 'Ext.Mixin',
	 
	 /*common code is used to provide reset functionality in the any form*/
	 onClearBtnClick:function(btn){ 
		 //getting form object
		 var form=this.getObj(btn,'form');
		//reset the form field
		form.reset();
		//Disabling the buttons like delete and duplicate when list reload
        this.disableButtonsOnListReload(form);
	 },
	 
	 /*common code is used to provide save functionality in the any form*/
	 onSaveBtnClick:function(btn){
		//saving the form
		this.saveForm(btn);
		//this.submitFormDetails(btn,Helper.CREATE_OPERATION,Helper.SAVING_MSG,Helper.SAVED_MSG,null);
		 
	 },
	 //common function to save the form
	 saveForm:function(btn){
		//get form object
		 var form= this.getObj(btn,'form');
		 var basicForm=form.getForm();
		 if(!basicForm.isValid()){
				return; 
			 }
		 if(basicForm.getValues().id != null && basicForm.getValues().id != ''){
			 //Showing the progress bar
			 this.showProgressWindow('Updating, please wait...','Updating...',btn);
		 }
		 else{
			 //Showing the progress bar
			 this.showProgressWindow('Saving, please wait...','Saving...',btn);
		 }
		//code to save record(create/update operation)
		 this.submitForm(btn,Helper.CREATE_OPERATION,Helper.SAVING_MSG,Helper.SAVED_MSG,null);
	 },
	 
	 /*common code is used to provide the delete functionality in the any form*/
	 onDeleteBtnClick:function(deleteBtn){ 
		 this.showConfirmation(deleteBtn,'Are you sure you want to delete this row?','Confirm?',
				 Helper.DELETE_OPERATION,Helper.DELETING_MSG,Helper.DELETED_MSG,null);
		
	 },
	 
	 //Common code to display the confirmation message before submision of form
	 showConfirmation:function(clickedBtn,confirmationMsg,title,operation,operationMsg,operationCompletedMsg,formValues){
		 var me=this;
		 Ext.Msg.show({
			   title:(title !="") ? title : 'Confirm?',
			   msg: (confirmationMsg != "") ? confirmationMsg : 'Are you sure you want to delete this row?',
			   buttons: Ext.Msg.YESNO,
			   icon:Ext.Msg.QUESTION,
			   animEl:clickedBtn.el,
			   fn: function(btn){
				   if(btn==='yes'){
					   //Showing the progress bar
					   me.showProgressWindow('Updating, please wait...','Updating...',clickedBtn);
						//submiting the record
						 me.submitForm(clickedBtn,operation,operationMsg,operationCompletedMsg,formValues);
					 }
					 else{
						 return;
					 }
			   }
			  
			});
	 },
	 
	 /*common code is used to provide the duplicate functionality in the any form*/
	 onDuplicateBtnClick:function(btn){
		//Showing the progress bar
		   this.showProgressWindow('Updating, please wait...','Updating...',btn);
		//code to save record(create/update operation)
		 this.submitForm(btn,Helper.DUPLICATE_OPERATION,Helper.SAVING_MSG,Helper.SAVED_MSG,null);
	 },
	 	 
	 /*common code is used to provide the refresh ( grid list) functionality in the any form*/
	 onRefreshBtnClick:function(btn){ 
		//Showing the progress bar
		 this.showProgressWindow('Updating, please wait...','Updating...',btn);
		 //getting grid object
		 var grid=this.getObj(btn,'grid');
		// To remove the all filters
		 grid.clearFilters(true);
		 //getting form object
		 var formObj=this.getObj(btn,'form');
		 //resetting the form on refresh button click
		 formObj.reset();
		 //Disabling the buttons like delete and duplicate when list reload
		 this.disableButtonsOnListReload(formObj);
		 // clearing the store of grid
		 grid.getStore().removeAll();
		 //reload the store of grid
		 grid.getStore().load(function(){
			 //Hide the progress bar upon success of operation
	         Ext.MessageBox.hide();
		 });
	 },
	 
	 /*Provide common functionality to enable the delete/duplicate buttons*/
	 enableButtonsOnRecordSelection:function(formObj){
		 if(formObj){
			//Searching the delete button
		 	var deleteBtn=Ext.ComponentQuery.query('button[text="Delete"]',formObj)[0];
		 	//Searching the duplicate button
		 	var duplicateBtn=Ext.ComponentQuery.query('button[text="Duplicate"]',formObj)[0];
		 	//Searching the copy button
		 	var copyBtn=Ext.ComponentQuery.query('button[text="Copy"]',formObj)[0];
			 if(deleteBtn){
				//enabling delete button
			 	deleteBtn.setDisabled(false);
			 }
			 if(duplicateBtn){
				//enabling duplicate button
				 duplicateBtn.setDisabled(false);
			 }
			 if(copyBtn){
				//enabling copy button
				 copyBtn.setDisabled(false);
			 }
		 }
		 
	 },
	 
	 /*Provide common functionality to disable the delete/duplicate buttons on list reload*/
	 disableButtonsOnListReload:function(formObj){
		 if(formObj){
			//Searching the delete button
		 	var deleteBtn=Ext.ComponentQuery.query('button[text="Delete"]',formObj)[0];
		 	//Searching the duplicate button
		 	var duplicateBtn=Ext.ComponentQuery.query('button[text="Duplicate"]',formObj)[0];
		 	//Searching the copy button
		 	var copyBtn=Ext.ComponentQuery.query('button[text="Copy"]',formObj)[0];
			 if(deleteBtn){
				//Disabling delete button
			 	deleteBtn.setDisabled(true);
			 }
			 if(duplicateBtn){
				//Disabling duplicate button
				 duplicateBtn.setDisabled(true);
			 }
			 if(copyBtn){
				//Disabling copy button
				 copyBtn.setDisabled(true);
			 }
		 }
		 
	 },
	 
	 /* function to get the form/grid object*/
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
	 
	 submitFormDetails:function(tbBtn,operation,operationMsg,successMsg,formValues){
         var me=this;
         var actionOperation='create';
         //getting grid object
         var grid=this.getObj(tbBtn,'grid');
         //get form object
         var form= this.getObj(tbBtn,'form');
         var basicForm=form.getForm();
         //Validating form data
         if(!basicForm.isValid()){
                return; 
          }
         if(operation==Helper.DELETE_OPERATION){ //delete operation
                //basicForm.getRecord().set('deleted',1);
                // var rec=basicForm.getRecord();
                // basicForm.setValues(rec.data);
                
                 actionOperation="update";
         }
         else if(operation==Helper.DUPLICATE_OPERATION){ //duplicate operation
                // var values=basicForm.getValues();
                //setting the id which shows we are going to insert  new record in db table
                // values.id=null;
                // basicForm.setValues(values);
                actionOperation="update";
         }
         else if(operation==Helper.COPY_OPERATION){ //copy operation
                /* if(formValues != null){
                      formValues.updateCount=null;
                      basicForm.setValues(formValues);
                }*/
                actionOperation="update";
         }
         else{
                //model.set('deleted','0');
         }
         debugger;
         
         /*Ext.Ajax.request({
        	 url     : form.url,
        	 method  : 'POST',
        	 jsonData: formValues,
        	 success: function(response){
        	 var grid = Ext.ComponentQuery.query('bookslist')[0];
        	 grid.getStore().load();
        	 }
        	 });*/
         
         var store = Ext.create('CapsPay.store.CallingService');//Ext.getStore('callingService');
         var operation = new Ext.data.Operation({ action: actionOperation });
         store.getProxy().url=form.url;
		    store.getProxy().setExtraParam("signatoryMaintenanceDto", formValues);
		    store.getProxy().create(operation, function(response) {
          if (response.success) {
                debugger; 
          }
          
		  });
  },

	 
	 /*function is called to save/delete/update/duplicate the form*/
	 submitForm:function(tbBtn,operation,operationMsg,successMsg,formValues){
		 var me=this;
		 //getting grid object
		 var grid=this.getObj(tbBtn,'grid');
		 //get form object
		 var form= this.getObj(tbBtn,'form');
		 var basicForm=form.getForm();
		 //Validating form data
		 if(!basicForm.isValid()){
			return; 
		 }
		 //get model of grid store
		 var model=grid.getStore().getModel().create();
		 
		 if(operation==Helper.DELETE_OPERATION){ //delete operation
			 basicForm.getRecord().set('deleted',1);
			 var rec=basicForm.getRecord();
			 basicForm.setValues(rec.data);
		 }
		 else if(operation==Helper.DUPLICATE_OPERATION){ //duplicate operation
			 var values=basicForm.getValues();
			 //setting the id which shows we are going to insert  new record in db table
			 values.id=null;
			 basicForm.setValues(values);
		 }
		 else if(operation==Helper.COPY_OPERATION){ //copy operation
			 if(formValues != null){
				 formValues.updateCount=null;
				 basicForm.setValues(formValues);
			 }
			
		 }
		 else{
			//model.set('deleted','0');
		 }
		 //setting the model values
		 model.set(basicForm.getValues());
		 form.submit({
			// waitMsg: operationMsg,
			 clientValidation: true,
			 params:model,
			 url:form.url,
			 contentType: "application/json; charset=utf-8",
			 timeOut:60000,
			 jsonData:true,
			 success:function(previousForm,result){
				 try {
	                 var record=Ext.decode(result.response.responseText);
	                 if(record != undefined){
	                	 me.updateStoreRecord(operation,record,grid,form);
	                 }
	             }
	             catch (ex) {
	            	 //Hide the progress bar upon success of operation
	                 Ext.MessageBox.hide();
	                 Ext.Msg.alert('Status', 'Exception: ' + ex.Message);
	
	             }
			 },
			 failure:function(previousForm,action){
				 //Hide the progress bar upon success of operation
		         Ext.MessageBox.hide();
				 if (action.failureType === Ext.form.action.Action.CLIENT_INVALID) {
	                 Ext.Msg.alert('CLIENT_INVALID', 'Something has been missed. Please check and try again.');
	             }
	             if (action.failureType === Ext.form.action.Action.CONNECT_FAILURE) {
	                 Ext.Msg.alert('CONNECT_FAILURE', 'Status: ' + action.response.status + ': ' + action.response.statusText);
	             }
	             if (action.failureType === Ext.form.action.Action.SERVER_INVALID) {
	                 Ext.Msg.alert('SERVER_INVALID', action.result.message);
	             }
			 }
		 });
	
	 },
	 
	 updateStoreRecord:function(operation,record,currentGrid,currentForm){
		 var gridStore=currentGrid.getStore();
		 if(operation == Helper.DELETE_OPERATION){ //To Remove the record from grid store after delete operation success
			 var recordIndex=gridStore.findExact('id',record.id);
			 gridStore.removeAt(recordIndex);
		 }
		 else{//To add the record into the grid store after save/update/copy/duplicate operation success in form
			 var recordIndex=gridStore.findExact('id',record.id);
			 if(recordIndex == -1){ //Add new record if record does not exist
				 gridStore.add(record);
				 recordIndex=gridStore.findExact('id',record.id);
				//select record after insertion
				  currentGrid.getSelectionModel().select(recordIndex);
			 }
			 else{ //updating record
				 gridStore.removeAt(recordIndex);
				 gridStore.insert(recordIndex,record);
				//select record after update
				 currentGrid.getSelectionModel().select(recordIndex);
			 }
			 
		 }
         //resetting the form
		 currentForm.reset();
       //Disabling the buttons like delete and duplicate when list reload
         this.disableButtonsOnListReload(currentForm);
		 //Hide the progress bar upon success of operation
         Ext.MessageBox.hide();
	 },
	 
	 showProgressWindow:function(msg,progressText,currentBtnClicked){
		 //Progress msg
		 Ext.MessageBox.show({
		       msg: (msg != "") ? msg :'Saving, please wait...',
		       progressText: progressText,
		       width:300,
		       wait:true,
		       waitConfig: {interval:200},
		       animEl: currentBtnClicked.el
		   });
	 }
});