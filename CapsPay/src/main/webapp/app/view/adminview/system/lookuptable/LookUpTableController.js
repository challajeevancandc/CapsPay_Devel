/**
 * This is look up table view controller
 * put all handler or listeners login here
 * @author kshahu
 */
Ext.define('CapsPay.view.adminview.system.lookuptable.LookUpTableController', {
	extend : 'Ext.app.ViewController',
	/*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	alias : 'controller.system-lookuptable-viewctrl',
		//Duplicating the form data
		onDuplicateBtnClick : function(btn) {
			var me = this;
			var formFieldValues = me.lookupReference('lookUpTableForm').getValues();
			// setting unique field blank to generate new record
			formFieldValues["lookupId"] = "";
			//Showing the progress bar
			me.showProgressWindow('Updating, please wait...', 'Updating...');
			//code to save record(create/update operation)
			me.submitFormDetails(Helper.DUPLICATE_OPERATION, me.lookupReference('lookUpTableGrid'), me.lookupReference('lookUpTableForm'), formFieldValues , true);
		},
		
		// Saving/Updating the form
		onSaveBtnClick : function(btn) {
			var me = this;
			currentForm = me.lookupReference('lookUpTableForm');
			currentGrid = me.lookupReference('lookUpTableGrid');
			var formFieldValues = currentForm.getValues();
			if(currentForm.isValid() && me.isLookupTableValid(me.lookupReference('txtLookupName'),me.lookupReference('txtValue'))){
				if (formFieldValues.lookupId != null && formFieldValues.lookupId != '') { // update the record
					me.saveFormDetails(currentGrid, currentForm, formFieldValues, true , true);
				} else { // new record saving
					me.saveFormDetails(currentGrid, currentForm, formFieldValues, false, true);
				}
			}
		},
		// Deleting the form
		onDeleteBtnClick : function(btn) {
			var me = this;
			currentForm = me.lookupReference('lookUpTableForm');
			currentGrid = me.lookupReference('lookUpTableGrid');
			var formFieldValues  = currentForm.getValues();
			formFieldValues.updateDatetime = null;
			//me.deleteFormDetails(me.currentGrid, me.currentForm, selectedRecord);
			if (!currentForm.isValid()) {
				return;
			}
			formFieldValues.deleted = 1;
			me.showConfirmation('Are you sure you want to delete me row?', 'Confirm', Helper.DELETE_OPERATION, currentGrid, currentForm, formFieldValues, false);
		},
				
		//Common code to display the confirmation message before submision of form
		showConfirmation : function(confirmationMsg, title, operation, currentGrid,	currentForm, formFieldValues, isGridListRefresh) {
			var me = this;
			Ext.Msg.show({
				title : 'Confirm',
				msg : 'Are you sure you want to delete this row?',
				buttons : Ext.Msg.YESNO,
				icon : Ext.Msg.QUESTION,
				fn : function(btn) {
					if (btn === 'yes') {
						//Showing the progress bar
						me.showProgressWindow('Updating, please wait...', 'Updating...');
						//submiting the record
						me.submitFormDetails(operation, currentGrid, currentForm, formFieldValues, isGridListRefresh);
					} else {
						return;
					}
				}

			});
		},
		
		//common function to save/update the form
		saveFormDetails : function(currentGrid, currentForm, formFieldValues, isUpdate, isGridListRefresh) {
			var me = this;
			formFieldValues.deleted = 0;
			if (!currentForm.isValid()) {
				return;
			}
			if (isUpdate) {
				//Showing the progress bar
				me.showProgressWindow('Updating, please wait...', 'Updating...');
			} else {
				//Showing the progress bar
				me.showProgressWindow('Saving, please wait...', 'Saving...');
			}
			//code to save record(create/update operation)
			me.submitFormDetails(Helper.CREATE_OPERATION, currentGrid, currentForm, formFieldValues, isGridListRefresh);
		},
		
		/*function is called to save/delete/update/duplicate the form */
		submitFormDetails : function(operation, currentGrid, currentForm, formValues, isGridListRefresh) {
			// add login user id
			formValues.updateUser = Helper.getLoginUserId();
			var me = this;
			//Validating form data
			if (!currentForm.isValid()) {
				return;
			}
			Ext.Ajax.request({
				url : currentForm.url,
				timeout: 120000, //120 seconds
				method : 'POST',
				jsonData : formValues,
				success : function(response) {
					try {
						var record = Ext.decode(response.responseText);
						Ext.MessageBox.hide();
						if (record != undefined) {
							//me.showPageSpecificMessageBasedUponUpdateCount(record);
							if(me.showPageSpecificMessageBasedUponUpdateCount(record)){
								if(currentGrid.modelName != undefined ) {
									// reset the form
									currentForm.reset();
									//Disabling the buttons like delete and duplicate when list reload
									me.disableButtonsOnListReload(currentForm);
									// reload grid data if isGridListRefresh = true
									me.reloadGrid(currentGrid,	currentForm);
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
					if (response.responseText) {
						Ext.Msg.alert('Error', response.responseText);
					} else {
						Ext.Msg.alert('Whoops', 'Something wrong happened!');
					}
				}
			});
		},
		
		
		isLookupTableValid : function(txtLookupName, txtValue) {
			if(txtLookupName.getValue()==='PROJECT-SPECIAL-RULE' && txtValue.getValue().trim().length > 20) {
				Helper.showMessage('Error','For lookup name PROJECT-SPECIAL-RULE, the value must not exceed 20 characters',null,Ext.MessageBox.ERROR);
				this.lookupReference('txtValue').focus();
				return false;
			}
			return true;
		}
});
