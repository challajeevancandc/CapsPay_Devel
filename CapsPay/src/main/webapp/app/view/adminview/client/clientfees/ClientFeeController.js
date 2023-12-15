/**
 * Client - Client Fee detail ViewController.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.client.clientfees.ClientFeeController', {
	extend : 'Ext.app.ViewController',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on respective button click
	 */
	mixins : ['CapsPay.util.CommonToolbarFunction'],
	alias : 'controller.client-clientfee-viewctrl',
	
	
	 clientFeeId: null,
	currentEffectiveDate : null,
	formFieldValues : '',
	
	onEffectiveSelectDate : function(combo, record, eOpts) {
		var me = this;
		var clientHeaderCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
		var clientId = clientHeaderCmb.getValue();
		me.lookupReference('effectiveDate').setValue(record.get('effectiveDate'));
		me.fetchClientFeeDetail(me.feeTypeId, record.get('effectiveDate').toString(), clientId);
	   me.currentEffectiveDate = record.get('effectiveDate');// Ext.util.Format.date(new Date(record.get('effectiveDate')), Helper.getDefaultDateFormat());
	},
	
	// On Grid Data selection populate detail form
	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		var me = this;
		if (selectedRecord != undefined) {
			// Getting the current form object
			me.currentForm = me.lookupReference(me.getView().formReference);
			me.enableButtonsOnRecordSelection(me.currentForm);
			// load record in form
			me.currentForm.loadRecord(selectedRecord);
			// calling me mixin function to enable the toolbar
			// buttons like save/delete/duplicate
		//	me.enableButtonsOnRecordSelection(me.currentForm);
		
		   me.feeTypeId = selectedRecord.get('feeTypeId');
			me.clientFeeId=selectedRecord.get('clientFeeId');
			var effectiveDate = selectedRecord.get('effectiveDate');
			// Load effective dated rows combo store
			var clientFeeEfectiveDateComboStore = me.getStore('clientEfectiveDateComboList');
			clientFeeEfectiveDateComboStore.getProxy().setExtraParams({
				feeTypeId : selectedRecord.get('feeTypeId'),
				clientId : selectedRecord.get('clientId')
			}); 
			clientFeeEfectiveDateComboStore.load(function(records, operation, success) {
				if (success) {
					if (records.length > 0) {
						// load change of day rule detail
						me.fetchClientFeeDetail(selectedRecord.get('feeTypeId'), null, selectedRecord.get('clientId'));
					}else{
						me.lookupReference('effectiveDateList').select();
					}
				}
			}); 
		}
	},
	
	fetchClientFeeDetail : function(feeTypeId, effectiveDate, clientId) {
		var me = this;
		var paramsObject = '';
		if (effectiveDate == null) {
			paramsObject = {
				'feeTypeId' : feeTypeId,
				'clientId' : clientId
			};
		} else {
			paramsObject = {
				'feeTypeId' : feeTypeId,
				'effectiveDate' : effectiveDate,
				'clientId' : clientId
			};
		}
		//me.showProgressWindow('Updating, please wait...', 'Updating...');
	  var clientFeeDetailStore = Helper.getStoreObject('clientFeesController/getclientDetails', 'CapsPay.model.client.ClientFee', paramsObject, false);
	   clientFeeDetailStore.load(function(records, operation, success) {
			if (success) { 
				Ext.MessageBox.hide();
				if (operation._response.responseText != "" && operation._response.responseText != undefined) { 
					// change of day detail data
					var clientDetailData = records;
					if (clientDetailData) {
						var effectiveDate = new Date();
						// populate the change of day detail
						for (var i = 0; i < clientDetailData.length; i++ ) {
							var clientDetailModel = Ext.create('CapsPay.model.client.ClientFee');
							Ext.apply(clientDetailModel.data, clientDetailData[i].data);
							if (clientDetailModel.get('effectiveDate')) {
								effectiveDate = clientDetailModel.get('effectiveDate');// Ext.util.Format.date(new Date(clientDetailModel.get('effectiveDate')), Helper.getDefaultDateFormat());
								me.currentEffectiveDate = effectiveDate;
							}
							me.lookupReference('effectiveDate').setValue(new Date(effectiveDate));
							if (me.lookupReference('effectiveDateList').getStore().getCount() > 0) {
								var effectiveDateListStore = me.lookupReference('effectiveDateList').getStore();
								var index = effectiveDateListStore.findExact('effectiveDate', effectiveDate);
								if (index > -1) {
									me.lookupReference('effectiveDateList').select(effectiveDateListStore.getAt(index));
								}
							}
							me.lookupReference('clientFeeForm').loadRecord(clientDetailModel);
					//	me.lookupReference('clientfeeEffectiveForm').loadRecord(clientDetailModel);
						}
					}
				} 
			} 
		});
	},

	onSaveBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('clientFeeForm');
		me.currentGrid = me.lookupReference('clientFeeGrid');
		var clientHeaderCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
		var formFieldValues = me.currentForm.getValues();
		me.formFieldValues = formFieldValues;
		formFieldValues.clientId = clientHeaderCmb.getValue();
		formFieldValues.feeType = me.lookupReference('feeTypeCombo').getSelectedRecord().get('feeType');
		formFieldValues.description = me.lookupReference('feeTypeCombo').getRawValue();
		var effeticeDateListStore = me.lookupReference('effectiveDateList').getStore();
		
		if (me.currentForm.isValid() && me.isClientFeeValid()) {
			
			if (me.formFieldValues.clientId != '' && me.lookupReference('effectiveDate').getValue() != undefined && effeticeDateListStore.getCount() > 0 ) {
				if (me.currentEffectiveDate != me.lookupReference('effectiveDate').getRawValue()) {
					var recordIndex = effeticeDateListStore.findExact('effectiveDate', me.lookupReference('effectiveDate').getRawValue());
					if (recordIndex > -1) {
						Helper.showMessage('Information', 'That effective date already exist - select it from the drop-down before making changes', null, Ext.MessageBox.INFO);
					} else { // create new effective date
						// me.formFieldValues = me.updateDetailId(me.formFieldValues, true);
						me.getConfirmation('Do you want to create a new effective-dated row?', 'Confirm',formFieldValues.clientId);
					}
				} else { // update record
					me.save(me);
				}
			} else { // new record
				me.getConfirmation('Do you want to create a new effective-dated row?', 'Confirm',formFieldValues.clientId);
			}
			
			
			// update the record
		/*	if (formFieldValues.clientFeeId != null && formFieldValues.clientFeeId != '') {
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true);
			} else { // new record saving
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, false);
			} */
		}
		
		},		
	
		
		// Common code to display the confirmation message before submision of form
	getConfirmation : function(confirmationMsg, title, clientId) {
		var me = this;
		Ext.Msg.show({
			title : (title != "") ? title : 'Confirm',
			msg : confirmationMsg,
			buttons : Ext.Msg.YESNO,
			icon : Ext.Msg.QUESTION,
			fn : function(btn) {
				if (btn === 'yes') {
					// submiting the record
					if (clientId != '' && clientId != undefined) {
						me.formFieldValues = me.updateDetailId(me.formFieldValues, true);
					}
					me.save(me);
				} else {
					if (clientId != '' && clientId != undefined) {
						me.formFieldValues = me.updateDetailId(me.formFieldValues, false);
						me.save(me);
					} else {
						return;
					}
				}
			}

		});
	},
	onDeleteBtnClick : function(btn) {
		this.currentForm = this.lookupReference(this.getView().formReference);
		this.currentGrid = this.lookupReference(this.getView().gridReference);
		var selectedRecord = this.currentForm.form._record.data;		
		selectedRecord.updateDatetime = null;
		this.deleteFormDetails(this.currentGrid, this.currentForm, selectedRecord);
		
	},			
	deleteFormDetails : function(currentGrid, currentForm, formFieldValues) {
		if (!currentForm.isValid()) {
			return;
		}
		formFieldValues.deleted = 1;
		this.showConfirmation('Are you sure you want to delete this row?', 'Confirm', Helper.DELETE_OPERATION, currentGrid, currentForm, formFieldValues, true);

	},	
	save : function(controller) {
		var me = controller;
		if (me.currentForm.isValid()) {
			
			// update the record
			if (me.formFieldValues.clientFeeId != null && me.formFieldValues.clientFeeId != '') {
				me.saveFormDetails(me.currentGrid, me.currentForm, me.formFieldValues, true,true);
			} else { // new record saving
				me.saveFormDetails(me.currentGrid, me.currentForm, me.formFieldValues, false,true);
			}
			// clear the effective combo
			me.lookupReference('effectiveDateList').getStore().removeAll();
		}
	},
	
	updateDetailId : function(formValues, isNewRecordUnderSameclientFeeId) {
		if (isNewRecordUnderSameclientFeeId) {
			
			formValues.clientFeeId=null;
		}
		return formValues;
	},
	
	
	onClearBtnClick : function() {
		var me = this;
		me.formFieldValues = '';
		me.clientFeeId = null;
		me.currentEffectiveDate = null;
		// Searching the delete button
		var deleteBtn = Ext.ComponentQuery.query('button[text="Delete"]', me.lookupReference('clientFeeForm'))[0];
		// Searching the duplicate button
		var duplicateBtn = Ext.ComponentQuery.query('button[text="Duplicate"]', me.lookupReference('clientFeeForm'))[0];

		if (deleteBtn) {
			// enabling delete button
			deleteBtn.setDisabled(true);
		}
		if (duplicateBtn) {
			// enabling duplicate button
			duplicateBtn.setDisabled(true);
		}
		me.lookupReference('effectiveDateList').getStore().removeAll();
		me.lookupReference('clientFeeForm').reset();
	},	
	
	
	isClientFeeValid : function() {
		var me = this;
		if (me.lookupReference('txtRate').getValue() == null) {
			Helper.showMessage('Error', "You must enter a Rate", null, Ext.MessageBox.INFO);
			return false;
		}
		return true;
	},
	populateFeeListBasedOnClient : function() {
		var me = this;
		var clientCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
		var clientFeeListStore = me.getStore('clientFeeList');
		// load cost group combo based on eor selection header combo
		Helper.getStoreRecordsBasedUponId(clientFeeListStore, clientCmb);
	},
	onFeeTypeComboSelect : function(cmb, record, eOpts) {
		var me =this;
		// Getting the current form object
		me.currentForm = me.lookupReference(me.getView().formReference);
		var list = cmb.valueCollection.items;
		if(list[0] != undefined){
			me.currentForm=me.lookupReference('techFeeFlag').setValue(list[0].data.isTechFee);
			me.currentForm=me.lookupReference('txtTechFeeRate').setValue(list[0].data.techFeeRate);
		}		
	}
	
});
