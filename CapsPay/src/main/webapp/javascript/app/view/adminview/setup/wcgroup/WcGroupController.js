/**
 * Admin's setup - W/C Group detail view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.wcgroup.WcGroupController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.setup-wcgroup-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on
	 * respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	
	//saving/updating the form
	onSaveBtnClick : function(btn) {
		this.currentForm = this.lookupReference('wcGroupForm');
		this.currentGrid = this.lookupReference('wcGroupGrid');
		var formFieldValues = this.currentForm.getValues();
		// update the record
		if (formFieldValues.wcGroupId != null && formFieldValues.wcGroupId != '') { 
			this.saveFormData(Helper.CREATE_OPERATION,this.currentGrid, this.currentForm, formFieldValues, true);
		} else { // new record saving
			this.saveFormData(Helper.CREATE_OPERATION,this.currentGrid, this.currentForm, formFieldValues, false);
		}
	},
	saveFormData : function(operation, currentGrid, currentForm, formValues,isUpdate) {
		var me =  this;
		// add login user id
		formValues.updateUser = Helper.getLoginUserId();
		if (!currentForm.isValid()) {
			return;
		}
		if (isUpdate) {
			//Showing the progress bar
			this.showProgressWindow('Updating, please wait...', 'Updating...');
		} else {
			//Showing the progress bar
			this.showProgressWindow('Saving, please wait...', 'Saving...');
		}
	    Ext.Ajax.request({
			url : this.currentForm.url,
			method : 'POST',
			jsonData : formValues,
			success : function(response) {
				try {
					debugger;
					var record = Ext.decode(response.responseText);
					if (record != undefined) {
						if(record.updateCount == -1){
							Helper.showMessage("Error","Wc Group already exists",null,Ext.MessageBox.ERROR);
							return ;
						}else{
							if(currentGrid.modelName != undefined){
								var modelObj = Ext.create(currentGrid.modelName);
								// copy all record data to model object
								Ext.apply(modelObj.data,record);
								var uniqueFieldNameToSearch = modelObj.getIdProperty();
								var uniqueValueToSearch = modelObj.get(uniqueFieldNameToSearch);
								me.updateStoreRecord(operation, record, currentGrid, currentForm,uniqueFieldNameToSearch,uniqueValueToSearch);
							}
							else{
								//Hide the progress bar upon success of operation
								Ext.MessageBox.hide();
							}
							
						}
						
					}
				} catch (ex) {
					//Hide the progress bar upon success of operation
					Ext.MessageBox.hide();
					Ext.Msg.alert('Status', 'Exception: ' + ex.Message);

				}
			},
			failure : function(response) {
				Ext.Msg.alert('Whoops', 'Something wrong happened!');
			}
		});
	}
});
