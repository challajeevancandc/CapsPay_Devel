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
	requires : ['CapsPay.view.adminview.rules.fringerulelines.FringeVendorSearchWindow', 'CapsPay.model.rules.FringeRuleLineDetail'],
	
	 clientFeeId: null,
	currentEffectiveDate : null,
	formFieldValues : '',
	
	onEffectiveSelectDate : function(combo, record, eOpts) {
		var me = this;
		// Helper.showProgressWin('Loading...','Please wait...');
		me.lookupReference('effectiveDate').setValue(record.get('effectiveDate'));
		me.fetchClientRuleLineDetail(me.feeTypeId, record.get('effectiveDate').toString());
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
			
			// store fringeLineId
          me.feeTypeId = selectedRecord.get('feeTypeId');
			me.clientFeeId=selectedRecord.get('clientFeeId');
			var effectiveDate = selectedRecord.get('effectiveDate');
			// Load effective dated rows combo store
			var clientRuleLineEfectiveDateComboStore = me.getStore('clientEfectiveDateComboList');
			clientRuleLineEfectiveDateComboStore.getProxy().setExtraParams({
				feeTypeId : selectedRecord.get('feeTypeId')
			}); 
			clientRuleLineEfectiveDateComboStore.load(function(records, operation, success) {
				if (success) {
					if (records.length > 0) {
						// load change of day rule detail
						me.fetchClientRuleLineDetail(selectedRecord.get('feeTypeId'), effectiveDate);
					}else{
						me.lookupReference('effectiveDateList').select();
					}
				}
			}); 
		}
	},
	
	fetchClientRuleLineDetail : function(feeTypeId, effectiveDate) {
		var me = this;
		var paramsObject = '';
		if (effectiveDate == null) {
			paramsObject = {
				'feeTypeId' : feeTypeId
			};
		} else {
			paramsObject = {
				'feeTypeId' : feeTypeId,
				'effectiveDate' : effectiveDate
			};
		}
	  var clientRuleLineDetailStore = Helper.getStoreObject('clientFeesController/getclientDetails', 'CapsPay.model.client.ClientFee', paramsObject, false);
	   clientRuleLineDetailStore.load(function(records, operation, success) {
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
