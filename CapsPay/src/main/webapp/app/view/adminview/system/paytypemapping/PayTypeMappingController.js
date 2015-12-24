/**
* view controller of system's PayTypeMapping view
* @author svangara
*/

Ext.define('CapsPay.view.adminview.system.paytypemapping.PayTypeMappingController', {
    extend: 'Ext.app.ViewController',
    /*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
    mixins:['CapsPay.util.CommonToolbarFunction'],
    alias: 'controller.system-paytypemapping-viewctrl',
    
    onWorkStatusSelect : function(cmb, rec,eOpts) {
		var workStatusDescCmb = this.lookupReference('workStatusDescCmb');
		var workStatusListByDistinctStatusStore = this.getStore('WorkStatusListByDistinctStatus');
		
		if (workStatusDescCmb.getValue()) {
			// To populate Work Status List
			workStatusListByDistinctStatusStore.getProxy().setExtraParams({
				'workStatusId' : workStatusDescCmb.getValue()
			});
			workStatusListByDistinctStatusStore.load();
		}
	},
    onContractSelect : function(cmb, rec, eOpts) {
		var contractNameCmb = this.lookupReference('contractNameCmb');
		var unionLocalStore = this.getStore('contractUnionComboListByContractId');
		
		if (contractNameCmb.getValue()) {
			// To populate Union Local Combo based on contractID
			unionLocalStore.getProxy().setExtraParams({
				'contractId' : contractNameCmb.getValue()
			});
			unionLocalStore.load();
		}
	},
	onContractUnionLocalSelect : function(cmb, rec, eOpts) {
		var contractUnionCmb = this.lookupReference('contractUnoinLocalCmb');
		var contractUnionScheduleStore = this.getStore('contractUnionScheduleComboListByUnionId');
		
		if (contractUnionCmb.getValue()) {
			// To populate Contract Union Schedule List based on UnionLocalId
			contractUnionScheduleStore.getProxy().setExtraParams({
				'contractUnionId' : contractUnionCmb.getValue()
			});
			contractUnionScheduleStore.load();
		}
	},
	onContractUnionLocalScheduleSelect : function(cmb, rec,eOpts) {
		var contractUnionScheduleCmb = this.lookupReference('contractUnoinScheduleCmb');
		var contractUnionScheduleOccStore = this.getStore('contractUnionScheduleOccupationComboListByScheduleId');
		
		if (contractUnionScheduleCmb.getValue()) {
			// To populate Contract Union Schedule Occupation List based on scheduleId
			contractUnionScheduleOccStore.getProxy().setExtraParams({
				'contractUnionScheduleId' : contractUnionScheduleCmb.getValue()
			});
			contractUnionScheduleOccStore.load();
		}
	},
	// Saving/Updating the form
	onSaveBtnClick : function(btn) {
		this.currentForm = this.lookupReference('payTypeMappingForm');
		this.currentGrid = this.lookupReference('payTypeMappingGrid');
		var formFieldValues = this.currentForm.getValues();
		formFieldValues.contractName = this.lookupReference('contractNameCmb').getRawValue();
		formFieldValues.unionId = this.lookupReference('contractUnoinLocalCmb').getRawValue();
		formFieldValues.scheduleName = this.lookupReference('contractUnoinScheduleCmb').getRawValue();
		if (this.lookupReference('contractUnoinScheduleOccupationCmb').getSelectedRecord()) {
			formFieldValues.occupationCode = this.lookupReference('contractUnoinScheduleOccupationCmb').getSelectedRecord().get('occupationCode');
		}
		
		if(this.currentForm.isValid()){
			if (formFieldValues.grossMappingId != null && formFieldValues.grossMappingId != '') { // update the record
				this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, true);
			} else { // new record saving
				this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, false);
			}
		}
	}
});
