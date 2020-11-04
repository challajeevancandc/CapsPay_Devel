/**
 * Admin's setup - cost code search view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.mainview.project.projectemployee.ExpenseWindowController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.project-projectemployee-expensewindow-viewctrl',
	mixins : ['CapsPay.util.CommonToolbarFunction'],

	parentViewController : null,

	onCalculateAmount : function() {
		var txtQuantity = this.lookupReference('txtQuantity').getValue();
		var txtRate = this.lookupReference('txtRate').getValue();
		var total = txtQuantity * txtRate;
		this.lookupReference('txtAmount').setValue(total);
	},

	onSaveBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('expenseWindowForm');
		me.currentGrid = me.lookupReference('expenseWindowGrid');
		var formFieldValues = me.currentForm.getValues();
		var expenseDefinitionCmb = me.lookupReference('expenseDefinitionCmb').getRawValue();
		formFieldValues.expenseName = expenseDefinitionCmb;
		formFieldValues.description = me.lookupReference('expenseOccupationCmb').getRawValue();
		formFieldValues.projectEmployeeId = me.lookupReference('txtProjectEmployeeId').getValue();
		if(formFieldValues.isActive && formFieldValues.isActive == 0) {
				Ext.Msg.show({
					title : 'Error',
					msg : 'You can not update this expense, because it is inactive',
					icon : Ext.Msg.INFO,
					buttons : Ext.Msg.OK
				});
				return;
		}
		if (me.currentForm.isValid()) {
			// update the record
			if (formFieldValues.projectEmployeeExpenseId != null && formFieldValues.projectEmployeeExpenseId != '') {
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true);
			} else { // new record saving
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, false);
			}
		}
	},

	onRefreshBtnClick : function(btn) {
		var me = this;
		var currentForm = me.lookupReference('expenseWindowForm');
		var currentGrid = me.lookupReference('expenseWindowGrid');
		var refreshBtn = Ext.ComponentQuery.query('button[text="Refresh"]', currentForm)[0];
		// disbale refresh button
		if (refreshBtn != undefined) {
			refreshBtn.disable();
		}
		// resetting the form on refresh button click
		currentForm.reset();
		// Disabling the buttons like delete and duplicate when list reload
		this.disableButtonsOnListReload(currentForm);
		// clearing the store of grid
		// reload the store of grid
		currentGrid.getStore().load(function() {
			if (refreshBtn != undefined) {
				refreshBtn.enable();
			}
		});
		me.lookupReference('expenseReadOnlyCombo').hide();
		me.lookupReference('expenseDefinitionCmb').show();
	},

	setExpenseWindowTrackingKeys : function() {
		var me = this;
		var trackingKeyRecord = Helper.getCurrentTrackingKeyData();
		if (trackingKeyRecord != undefined) {
			if (trackingKeyRecord.tk1Allow == 1) {
				me.lookupReference('expWinTk1Value').setFieldLabel(trackingKeyRecord.tk1Name);
				me.lookupReference('expWinTk1Column').setText(trackingKeyRecord.tk1Name);
				me.lookupReference('expWinTk1Value').show();
				me.lookupReference('expWinTk1Column').show();
			} else {
				me.lookupReference('expWinTk1Value').hide();
				me.lookupReference('expWinTk1Column').hide();
			}

			if (trackingKeyRecord.tk2Allow == 1) {
				me.lookupReference('expWinTk2Value').setFieldLabel(trackingKeyRecord.tk2Name);
				me.lookupReference('expWinTk2Column').setText(trackingKeyRecord.tk2Name);
				me.lookupReference('expWinTk2Value').show();
				me.lookupReference('expWinTk2Column').show();
			} else {
				me.lookupReference('expWinTk2Value').hide();
				me.lookupReference('expWinTk2Column').hide();
			}

			if (trackingKeyRecord.tk3Allow == 1) {
				me.lookupReference('expWinTk3Value').setFieldLabel(trackingKeyRecord.tk3Name);
				me.lookupReference('expWinTk3Column').setText(trackingKeyRecord.tk3Name);
				me.lookupReference('expWinTk3Value').show();
				me.lookupReference('expWinTk3Column').show();
			} else {
				me.lookupReference('expWinTk3Value').hide();
				me.lookupReference('expWinTk3Column').hide();
			}

			if (trackingKeyRecord.tk4Allow == 1) {
				me.lookupReference('expWinTk4Value').setFieldLabel(trackingKeyRecord.tk4Name);
				me.lookupReference('expWinTk4Column').setText(trackingKeyRecord.tk4Name);
				me.lookupReference('expWinTk4Value').show();
				me.lookupReference('expWinTk4Column').show();
			} else {
				me.lookupReference('expWinTk4Value').hide();
				me.lookupReference('expWinTk4Column').hide();
			}

			if (trackingKeyRecord.tk5Allow == 1) {
				me.lookupReference('expWinTk5Value').setFieldLabel(trackingKeyRecord.tk5Name);
				me.lookupReference('expWinTk5Column').setText(trackingKeyRecord.tk5Name);
				me.lookupReference('expWinTk5Value').show();
				me.lookupReference('expWinTk5Column').show();
			} else {
				me.lookupReference('expWinTk5Value').hide();
				me.lookupReference('expWinTk5Column').hide();
			}
		}
	},
	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		var me = this;
		if (selectedRecord != undefined) {
			me.lookupReference('expenseWindowForm').loadRecord(selectedRecord);
			if(selectedRecord.getData().isActive == 1){
				me.lookupReference('expenseReadOnlyCombo').hide();
				me.lookupReference('expenseDefinitionCmb').show();
			} else {
				me.lookupReference('expenseDefinitionCmb').hide();
				me.lookupReference('expenseReadOnlyCombo').show();
				me.lookupReference('expenseReadOnlyCombo').setValue(selectedRecord.getData().expenseName);
			}
			
			me.enableButtonsOnRecordSelection(me.lookupReference('expenseWindowForm'));
		}
	},
	enableButtonsOnRecordSelection : function(currentForm) {
        if (currentForm) {
            // Searching the delete button
            var deleteBtn = Ext.ComponentQuery.query('button[text="Delete"]', currentForm)[0];
            if (deleteBtn) {
                // enabling delete button
                deleteBtn.setDisabled(false);
            }
        }
    },
    /* function is called to save/delete/update/duplicate the form */
	submitFormDetails : function(operation, currentGrid, currentForm, formValues, isGridListRefresh) {
		// add login user id
		formValues.updateUser = Helper.getLoginUserId();
		var me = this;
		// Validating form data
		if (!currentForm.isValid()) {
			return;
		}
		Ext.Ajax.setTimeout(6000000);
		Ext.Ajax.request({
			url : currentForm.url,
			timeout : 6000000, // 120 seconds
			method : 'POST',
			jsonData : formValues,
			success : function(response) {
				try {
					var record = Ext.decode(response.responseText);
					if (record != undefined) {
						// me.showPageSpecificMessageBasedUponUpdateCount(record);
						me.reloadGrid(currentGrid, currentForm);
						
						// hide and show form data
						Ext.MessageBox.hide();
						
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
				} else {
					// Ext.Msg.alert('Whoops', 'Something wrong happened!');
				}
			}
		});
	}
    
});
