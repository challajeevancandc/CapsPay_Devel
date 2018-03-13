/**
 * view controller of system's Other Pay Definition view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.system.otherpaydefinition.OtherPayDefinitionController', {
	extend : 'Ext.app.ViewController',
	/* this mixin provides the save/delete/update/clear/refresh functionality on respective button click */
	mixins : ['CapsPay.util.CommonToolbarFunction'],
	alias : 'controller.system-otherpaydefinition-viewctrl',
	otherPayScaleRateList : [],
	otherPayScaleRateId : undefined,
	
	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		var me = this;
		if (selectedRecord != undefined) {
			me.onClearBtnClick();
			// Getting the current form object
			me.currentForm = me.lookupReference('otherPayDefinitionForm');
			// load record in form
			me.currentForm.loadRecord(selectedRecord);
			// setting the contract name and contract scale rate
			if (selectedRecord.get('otherPayScaleRateList') != null && selectedRecord.get('otherPayScaleRateList').length > 0) {
				me.otherPayScaleRateList = selectedRecord.get('otherPayScaleRateList');
			} else {
				me.otherPayScaleRateList = [];
			}
			// calling this mixin function to enable the toolbar buttons like save/delete/duplicate
			me.enableButtonsOnRecordSelection(me.currentForm);
		}
	},
	// Reseting the form
	onClearBtnClick : function(btn) {
		var me = this;
		me.otherPayScaleRateList = [];
		me.otherPayScaleRateId = undefined;
		me.resetFormFields(me.lookupReference('otherPayDefinitionForm'));
	},

	// Refreshing the grid data
	onRefreshBtnClick : function(btn) {
		var me = this;
		me.otherPayScaleRateList = [];
		me.otherPayScaleRateId = undefined;
		me.reloadGrid(me.lookupReference('otherPayDefinitionGrid'), me.lookupReference('otherPayDefinitionForm'));
	},

	onContractNameSelect : function(combo, record, eOpts) {
		var me = this;
		for (var i = 0; i < me.otherPayScaleRateList.length; i++ ) {
			if (record.get('contractId') == me.otherPayScaleRateList[i].contractId) {
				if (me.otherPayScaleRateList[i].scaleRate != undefined) {
					me.lookupReference('contractScaleRateField').setValue(me.otherPayScaleRateList[i].scaleRate);
					me.lookupReference('contractAffectsOtRateField').setValue(me.otherPayScaleRateList[i].isAffectsOtRate);
					me.lookupReference('contractAffectsNightPremiumField').setValue(me.otherPayScaleRateList[i].isAffectsNightPremium);
					me.otherPayScaleRateId = me.otherPayScaleRateList[i].otherPayScaleRateId;
					break;
				} else {
					me.lookupReference('contractScaleRateField').setValue(0);
					me.lookupReference('contractAffectsOtRateField').setValue(0);
					me.lookupReference('contractAffectsNightPremiumField').setValue(0);
					me.otherPayScaleRateId = undefined;
					break;
				}
			} else {
				me.lookupReference('contractScaleRateField').setValue(0);
				me.lookupReference('contractAffectsOtRateField').setValue(0);
				me.lookupReference('contractAffectsNightPremiumField').setValue(0);
				me.otherPayScaleRateId = undefined;
			}
		}
	},

	onSaveBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('otherPayDefinitionForm');
		me.currentGrid = me.lookupReference('otherPayDefinitionGrid');
		var formFieldValues = me.currentForm.getValues();
		formFieldValues.userId = Helper.getLoginData().userId;
		if ((me.lookupReference('contractNameCombo').getValue() != null)) {
			me.otherPayScaleRateList = [{
				contractId : (me.lookupReference('contractNameCombo').getValue() != null) ? me.lookupReference('contractNameCombo').getValue() : null,
				otherPayDefinitionId : formFieldValues.otherPayDefinitionId != '' ? formFieldValues.otherPayDefinitionId : null,
				// otherPayScaleRateId : (this.otherPayScaleRateList[0] != undefined) ? this.otherPayScaleRateList[0].otherPayScaleRateId : null,
				otherPayScaleRateId : (me.otherPayScaleRateId != undefined) ? me.otherPayScaleRateId : null,
				scaleRate : me.lookupReference('contractScaleRateField').getValue(),
				isAffectsOtRate : me.lookupReference('contractAffectsOtRateField').getValue() == true ? 1 : 0,
				isAffectsNightPremium : me.lookupReference('contractAffectsNightPremiumField').getValue() == true ? 1 : 0,
				deleted : 0,
				updateCount : 0,
				updateDatetime : null,
				updateUser : Helper.getLoginUserId()
			}];
			formFieldValues.otherPayScaleRateList = me.otherPayScaleRateList;
		}
		if (me.currentForm.isValid()) {
			// update the record
			if (formFieldValues.otherPayDefinitionId != null && formFieldValues.otherPayDefinitionId != '') {
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true);
			} else { // new record saving
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, false);
			}
		}
	}
});
