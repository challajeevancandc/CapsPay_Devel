/**
 * view controller of setup's office detail view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.offices.OfficeController', {
	extend : 'Ext.app.ViewController',
	/* this mixin provides the save/delete/update/clear/refresh functionality on respective button click */
	mixins : ['CapsPay.util.CommonToolbarFunction'],
	alias : 'controller.setup-office-viewctrl',
	
	initViewModel : function(viewModel) {
		var store = viewModel.getStore('setupOfficesList');
		var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
		if (eorCmb) {
			store.getProxy().setExtraParams({
				'eorId' : eorCmb.getValue()
			});
			store.load();
		}
	},

	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		if (selectedRecord != undefined) {
			var me = this;
			// Getting the current form object
			me.currentForm = me.lookupReference('officeForm');
			me.getStore('stateComboList').filter('iso', selectedRecord.get('country'));
			// load record in form
			me.currentForm.loadRecord(selectedRecord);
			// calling this mixin function to enable the toolbar
			// buttons like save/delete/duplicate
			me.enableButtonsOnRecordSelection(me.currentForm);
		}
	},
	afterViewRender : function() {
		var me = this;
		var stateStore = me.getStore('stateComboList');
		stateStore.filter('iso', 'US');
		me.populateBankAccount();
	},
	onCountrySelect : function(cmb, rec, eOpts) {
		var me = this;
		var countryCombo = me.lookupReference('countryCombo');
		me.lookupReference('stateCombo').clearValue();
		var stateStore = me.getStore('stateComboList');
		if (countryCombo.getValue()) {
			stateStore.filter('iso', countryCombo.getValue());
		}
	},
	populateBankAccount : function() {
        var me = this;
        var eorId = Ext.ComponentQuery.query('#headerEorComboItemId')[0].getValue();
        var bankAccountStore = me.getStore('bankAccountList');
        bankAccountStore.getProxy().setExtraParams({
            'eorId' : eorId
        });
        bankAccountStore.load();
    },
    
    onDeleteBtnClick : function(btn) {
    	var me = this;
		var currentForm = this.lookupReference(this.getView().formReference);
		var currentGrid = this.lookupReference(this.getView().gridReference);
		var formFieldValues = currentGrid.getSelectionModel().getSelection()[0].data;
		formFieldValues.updateDatetime = null;
		formFieldValues.deleted = 1;
		
		if (!currentForm.isValid()) {
			return;
		}
		
		//this.showConfirmation('Are you sure you want to delete this row?', 'Confirm', Helper.DELETE_OPERATION, currentGrid, currentForm, formFieldValues, false);
		
		Ext.Msg.show({
			title : 'Confirm',
			msg : 'Are you sure you want to delete this row?',
			buttons : Ext.Msg.YESNO,
			icon : Ext.Msg.QUESTION,
			fn : function(btn) {
				if (btn === 'yes') {
					//me.submitFormDetails(operation, currentGrid, currentForm, formFieldValues, isGridListRefresh);
					me.submitOfficeDetails(me.lookupReference('officeGrid'), me.currentForm, formFieldValues, true);
				} else {
					return;
				}
			}

		});

	},
    
	// Saving/Updating the form
	onSaveBtnClick : function(btn) {
		var me = this;
		var currentForm = me.lookupReference('officeForm');
		var formFieldValues = me.currentForm.getValues();
		formFieldValues.deleted = 0;
		if (this.currentForm.isValid() && Validation.isValidZipCode(me.lookupReference('countryCombo'), me.lookupReference('stateCombo'), me.lookupReference('txtZip'))) {
			if (formFieldValues.officeId != null && formFieldValues.officeId != '') { // update the record				
				me.submitOfficeDetails(me.lookupReference('officeGrid'), currentForm, formFieldValues, true);
			} else { // new record saving
				me.submitOfficeDetails(me.lookupReference('officeGrid'), currentForm, formFieldValues, false);
			}
		}
	},
	
	submitOfficeDetails : function(currentGrid, currentForm, formValues, isUpdate, isGridListRefresh) {
		var me = this;
		var operation = formValues.deleted == 0 ? Helper.CREATE_OPERATION : Helper.DELETE_OPERATION;
		formValues.updateUser = Helper.getLoginUserId();
		
		if (!currentForm.isValid()) {
			Helper.showMessage('Warning', "Changes will not be saved until all the required fields are completed!", null, Ext.MessageBox.ALERT);
			return;
		}
		if (isUpdate) {
			// Showing the progress bar
			this.showProgressWindow('Updating, please wait...', 'Updating...');
		} else {
			// Showing the progress bar
			this.showProgressWindow('Saving, please wait...', 'Saving...');
		}
	
		Ext.Ajax.setTimeout(6000000);
		Ext.Ajax.request({
			url : currentForm.url,
			timeout : 6000000, // 120 seconds
			method : 'POST',
			jsonData : formValues,
			success : function(response) {
				var record = Ext.decode(response.responseText);
				me.saveOfficeBankMappings(record, currentGrid, currentForm, operation, isGridListRefresh);
				
			},
			failure : function(response) {
				if (response.responseText) {
					Ext.Msg.alert('Error', response.responseText);
				}
			}
		});
	},
	
	saveOfficeBankMappings : function(officeRrecord, currentGrid, currentForm, operation, isGridListRefresh) {
		var me = this;
		officeRrecord.eorId = Ext.ComponentQuery.query('#headerEorComboItemId')[0].getValue();
		var url = 'officeController/saveOrUpdateOfficeBankMapping';
		Ext.Ajax.request({
			url : url,
			timeout : 6000000, // 120 seconds
			method : 'POST',
			jsonData : officeRrecord,
			success : function(response) {
				try {
					var record = Ext.decode(response.responseText);
					if (currentGrid.modelName != undefined) {
						if (isGridListRefresh == null || !isGridListRefresh) {
							var modelObj = Ext.create(currentGrid.modelName);
							// copy all record data to model object
							Ext.apply(modelObj.data, record);
							var uniqueFieldNameToSearch = modelObj.getIdProperty();
							var uniqueValueToSearch = modelObj.get(uniqueFieldNameToSearch);
							if (record.updateCount != undefined && record.updateCount >= 0) {
								me.updateStoreRecord(operation, record, currentGrid, currentForm, uniqueFieldNameToSearch, uniqueValueToSearch);
							}
						} else {
							me.reloadGrid(currentGrid, currentForm);
						}
						
					}	
				} catch (ex) {
					// Hide the progress bar upon success of operation
					Ext.MessageBox.hide();
					if (ex.Message) {
						Ext.Msg.alert('Status', 'Exception: ' + ex.Message);
					}
				}
			},
			failure : function(response) {
				if (response.responseText) {
					Ext.Msg.alert('Error', response.responseText);
				}
			}
		});
	},
	
	onClearBtnClick : function(btn) {
		var me = this;
		me.resetFormFields(me.lookupReference('officeForm'));
		me.getStore('stateComboList').filter('iso', 'US');
	},

	// Refreshing the grid data
	onRefreshBtnClick : function(btn) {
		var me = this;
		me.reloadGrid(me.lookupReference('officeGrid'), me.lookupReference('officeForm'));
		me.getStore('stateComboList').filter('iso', 'US');
		me.populateBankAccount();
	}
});
