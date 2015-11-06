/**
 * Client - Client Gross Cost Code detail ViewController.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.client.clientgrosscostcodes.ClientGrossCostCodeDetailController',
{
	extend : 'Ext.app.ViewController',
	/*
	 * this mixin provides the save/delete/update/clear/refresh
	 * functionality on respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	alias : 'controller.client-clientgrosscostcodedetail-viewctrl',
	populateClientGrossCostCodeListBasedUponClient : function() {
		var clientCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
		var clientGrossCostCodeListStore = this.getStore('clientGrossCostCodeMappingList');
		// load cost group combo based on eor selection header combo
		Helper.getStoreRecordsBasedUponId(clientGrossCostCodeListStore, clientCmb);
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
	onSaveBtnClick : function(btn) {
		this.currentForm = this.lookupReference('clientGrossCostCodeForm');
		this.currentGrid = this.lookupReference('clientGrossCostCodeGrid');
		var clientHeaderCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
		var formFieldValues = this.currentForm.getValues();
		formFieldValues.clientId = clientHeaderCmb.getValue();
		
		formFieldValues.contractName = this.lookupReference('contractNameCmb').getRawValue();
		formFieldValues.unionId = this.lookupReference('contractUnoinLocalCmb').getRawValue();
		formFieldValues.scheduleName = this.lookupReference('contractUnoinScheduleCmb').getRawValue();
		formFieldValues.occupationCode = this.lookupReference('contractUnoinScheduleOccupationCmb').getSelectedRecord().get('occupationCode');
		
		if(this.currentForm.isValid()) {
			if (formFieldValues.ClientGrossCostCodeId != null && formFieldValues.ClientGrossCostCodeId != '') { // update the record
				this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, true);
			} else { // new record saving
				this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, false);
			}
		}
	}
});
