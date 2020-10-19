/**
 * ConsecDayRules view controller
 * 
 * @author svangara
 */
Ext.define('CapsPay.view.adminview.rules.sohrules.SOHRuleController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.rules-sohrules-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on respective button click
	 */
	mixins : ['CapsPay.util.CommonToolbarFunction'],
	requires : ['CapsPay.model.rules.SOHRuleHeader', 'CapsPay.model.rules.SOHRule'],
	formFieldValues : '',
	sohRuleId : null,
	currentEffectiveDate : null,

	onEffectiveDateSelect : function(combo, record, eOpts) {
		var me = this;
		Helper.showProgressWin('Loading...', 'Please wait...');
		me.lookupReference('effectiveDate').setValue(record.get('effectiveDate'));
		me.fetchSOHRuleHeader(me.sohRuleId, record.get('effectiveDate').toString());
		me.currentEffectiveDate = record.get('effectiveDate');
	},

	// On Grid Data selection populate detail form
	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		var me = this;
		if (selectedRecord != undefined) {
			Helper.showProgressWin('Loading...', 'Please wait...');
			// store sohRuleId
			me.sohRuleId = selectedRecord.get('sohRuleId');
			// Getting the current form object
			me.currentForm = me.lookupReference('sohRulesForm');
			// load record in form
			me.currentForm.reset();
			me.currentForm.loadRecord(selectedRecord);
			// calling this mixin function to enable the toolbar
			// buttons like save/delete/duplicate
			me.enableButtonsOnRecordSelection(me.currentForm);

			// Load effective dated rows combo store
			var sohRuleEffectiveDateComboStore = me.getStore('sohRuleEfectiveDateComboList');
			sohRuleEffectiveDateComboStore.getProxy().setExtraParams({
				sohRuleId : selectedRecord.get('sohRuleId')
			});
			sohRuleEffectiveDateComboStore.load(function(records, operation, success) {
				if (success) {
					if (records.length > 0) {
						// load SOH rule Header
						me.fetchSOHRuleHeader(selectedRecord.get('sohRuleId'), null);
					}
				}
			});
		}
	},

	fetchSOHRuleHeader : function(sohRuleId, effectiveDate) {
		var me = this;
		var paramsObject = '';
		if (effectiveDate == null) {
			paramsObject = {
				'sohRuleId' : sohRuleId
			};
		} else {
			paramsObject = {
				'sohRuleId' : sohRuleId,
				'effectiveDate' : effectiveDate
			};
		}
		var sohRuleHeaderStore = Helper.getStoreObject('sohRulesController/getSOHRuleHeaderList', 'CapsPay.model.rules.SOHRuleHeader', paramsObject, false);
		sohRuleHeaderStore.load(function(records, operation, success) {
			if (success) {
				Ext.MessageBox.hide();
				if (operation._response.responseText != "" && operation._response.responseText != undefined) {
					var sohRuleHeaderData = records[0];
					var effectiveDate = new Date();
					if (sohRuleHeaderData) {
						if (sohRuleHeaderData.get('effectiveDate')) {
							effectiveDate = sohRuleHeaderData.get('effectiveDate');
							me.currentEffectiveDate = sohRuleHeaderData.get('effectiveDate');
						}
						me.lookupReference('sohRuleHeaderForm').loadRecord(sohRuleHeaderData);
						me.lookupReference('effectiveDate').setValue(effectiveDate);
						if (me.lookupReference('effectiveDateList').getStore().getCount() > 0) {
							var effectiveDateListStore = me.lookupReference('effectiveDateList').getStore();
							var index = effectiveDateListStore.findExact('effectiveDate', effectiveDate);
							if (index > -1) {
								me.lookupReference('effectiveDateList').select(effectiveDateListStore.getAt(index));
							}
						}
					}
				}
			}
		});
	},

	// saving/updating the form
	onSaveBtnClick : function(btn) {
		var me = this;
		me.formFieldValues = me.prepareRequestObject();
		// checking effective date exists or not
		var effeticeDateListStore = me.lookupReference('effectiveDateList').getStore();
		
		if (me.currentForm.isValid()) {
			if(me.lookupReference('locationList').getSelectedRecord()) {
				me.formFieldValues.sohRulesHeaderDto.locationId = me.lookupReference('locationList').getSelectedRecord().get('locationId');
			}
			if (me.formFieldValues.sohRuleId != '' && me.lookupReference('effectiveDate').getValue() != undefined && effeticeDateListStore.getCount() > 0) {
				if (me.currentEffectiveDate != me.lookupReference('effectiveDate').getRawValue()) {
					var recordIndex = effeticeDateListStore.findExact('effectiveDate', me.lookupReference('effectiveDate').getRawValue());
					if (recordIndex > -1) {
						Helper.showMessage('Information', 'That effective date already exist - select it from the drop-down before making changes', null, Ext.MessageBox.INFO);
					} else { // create new effective date
						// me.formFieldValues = me.updateDetailId(me.formFieldValues, true);
						me.getConfirmation('Do you want to create a new effective-dated row?', 'Confirm', me.formFieldValues.sohRuleId);
					}
				} else { // update record
					me.save(me);
				}
			} else { // new record
				me.getConfirmation('Do you want to create a new effective-dated row?', 'Confirm', me.formFieldValues.sohRuleId);
			}
		}
	},

	// Common code to display the confirmation message before submision of form
	getConfirmation : function(confirmationMsg, title, sohRuleId) {
		var me = this;
		Ext.Msg.show({
			title : (title != "") ? title : 'Confirm?',
			msg : confirmationMsg,
			buttons : Ext.Msg.YESNO,
			icon : Ext.Msg.QUESTION,
			fn : function(btn) {
				if (btn === 'yes') {
					// submiting the record
					if (sohRuleId != '' && sohRuleId != undefined) {
						me.formFieldValues = me.updateDetailId(me.formFieldValues, true);
					}
					me.save(me);
				} else {
					if (sohRuleId != '' && sohRuleId != undefined) {
						me.formFieldValues = me.updateDetailId(me.formFieldValues, false);
						me.save(me);
					} else {
						return;
					}
				}
			}
		});
	},
	
	updateDetailId : function(formValues, isNewRecordUnderSameSOHRuleId) {
		if (isNewRecordUnderSameSOHRuleId) {
			formValues.sohRulesHeaderDto.sohRuleHeaderId = null;
		}
		return formValues;
	},

	prepareRequestObject : function() {
		var me = this;
		me.currentForm = me.lookupReference('sohRulesForm');
		me.currentGrid = me.lookupReference('sohRulesGrid');
		var sohRule = me.lookupReference('sohRuleForm').getValues();
		sohRule.userId = Helper.getLoginData().userId;
		var sohRuleHeader = me.lookupReference('sohRuleHeaderForm').getValues();
		sohRuleHeader.effectiveDate = me.lookupReference('effectiveDate').getRawValue();

		sohRule.sohRulesHeaderDto = sohRuleHeader;
		me.formFieldValues = sohRule;
		return me.formFieldValues;
	},

	/* function to provide the duplicate functionality */
	
	// Common code to display the confirmation message before submision of form
	showConfirmation : function(confirmationMsg, title, operation, currentGrid, currentForm, formFieldValues, isGridListRefresh) {
		var me = this;
		Ext.Msg.show({
			title : (title != "") ? title : 'Confirm',
			msg : (confirmationMsg != "") ? confirmationMsg : 'Are you sure you want to delete this row?',
			buttons : Ext.Msg.YESNO,
			icon : Ext.Msg.QUESTION,
			fn : function(btn) {
				if (btn === 'yes') {
					// Showing the progress bar
					me.showProgressWindow('Updating, please wait...', 'Updating...');
					// submiting the record
					me.submitFormDetails(operation, currentGrid, currentForm, formFieldValues, isGridListRefresh);
					// clear the effective date combo
					me.lookupReference('effectiveDateList').getStore().removeAll();
				} else {
					return;
				}
			}
		});
	},

	save : function(controller) {
		var me = controller;
		if (me.currentForm.isValid()) {
			me.formFieldValues.deleted = 0;
			// update the record
			if (me.formFieldValues.sohRuleId != null && me.formFieldValues.sohRuleId != '') {
				me.showProgressWindow('Updating, please wait...', 'Updating...');
				this.submitFormDetails(me.currentGrid, me.currentForm, me.formFieldValues, true);
			} else { // new record saving
				me.showProgressWindow('Saving, please wait...', 'Saving...');
				this.submitFormDetails(me.currentGrid, me.currentForm, me.formFieldValues, false);
			}
			// clear the effective date combo
			me.lookupReference('effectiveDateList').getStore().removeAll();
		}
	},

	onClearBtnClick : function() {
		var me = this;
		me.formFieldValues = '';
		me.sohRuleId = null;
		me.currentEffectiveDate = null;
		// Searching the delete button
		var deleteBtn = Ext.ComponentQuery.query('button[text="Delete"]', me.lookupReference('sohRulesForm'))[0];
		// Searching the duplicate button
		var duplicateBtn = Ext.ComponentQuery.query('button[text="Duplicate"]', me.lookupReference('sohRulesForm'))[0];

		if (deleteBtn) {
			// enabling delete button
			deleteBtn.setDisabled(true);
		}
		if (duplicateBtn) {
			// enabling duplicate button
			duplicateBtn.setDisabled(true);
		}
		me.lookupReference('effectiveDateList').getStore().removeAll();
		me.lookupReference('sohRulesForm').reset();
	},

	// Refreshing the grid data
	onRefreshBtnClick : function(btn) {
		var me = this;
		me.reloadGrid(me.lookupReference(me.getView().gridReference), me.lookupReference(me.getView().formReference));
		// clear the effective date combo
		me.lookupReference('effectiveDateList').getStore().removeAll();
	},
	
	submitFormDetails : function(currentGrid, currentForm, formValues, isGridListRefresh) {
		var me = this;
		// add login user id
		formValues.updateUser = Helper.getLoginUserId();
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
						me.onRefreshBtnClick();
						if(record.message && record.message.length > 0){
                            Ext.Msg.alert('Information', record.message);
						} else {
							Ext.MessageBox.hide();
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
				} else {
					// Ext.Msg.alert('Whoops', 'Something wrong happened!');
				}
			}
		});
	},
	onDeleteBtnClick : function(btn) {
		var me = this;
		this.currentForm = this.lookupReference(this.getView().formReference);
		this.currentGrid = this.lookupReference(this.getView().gridReference);
		var selectedRecord = this.currentGrid.getSelectionModel().getSelection()[0].data;
		selectedRecord.updateDatetime = null;
		selectedRecord.deleted = 1;
		
		Ext.Msg.show({
			title : 'Confirm',
			msg :  'Are you sure you want to delete this row?',
			buttons : Ext.Msg.YESNO,
			icon : Ext.Msg.QUESTION,
			fn : function(btn) {
				if (btn === 'yes') {
					// Showing the progress bar
					me.showProgressWindow('Updating, please wait...', 'Updating...');
					// submiting the record
					me.submitFormDetails(me.currentGrid, me.currentForm, selectedRecord,true);
				} else {
					return;
				}
			}

		});
		
	},
	
});