/**
 * Client - Client Other Pay Cost Code detail ViewController.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.client.clientotherpaycostcodes.ClientOtherPayCostCodeDetailController',
{
	extend : 'Ext.app.ViewController',
	/*
	 * this mixin provides the save/delete/update/clear/refresh
	 * functionality on respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	alias : 'controller.client-clientotherpaycostcodedetail-viewctrl',

	onContractSelect : function(cmb, rec, eOpts) {
		var me = this;
		var contractNameCmb = this.lookupReference('contractComboForClientOtherPayCostCode');
//						this.lookupReference('dspContractType').setValue(cmb.getSelectedRecord().get('contractType'));
		var clientCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
		var unionLocalStore = this.getStore('contractUnionComboListByContractId');
		var store = this.getStore('clientOtherPayCostCodeMappingList');
		
		if (contractNameCmb.getValue()) {
			// To populate Union Local Combo based on contractID
			unionLocalStore.getProxy().setExtraParams({
				'contractId' : contractNameCmb.getValue()
			});
			unionLocalStore.load();
			
			store.getProxy().setExtraParams({
				'contractId' : contractNameCmb.getValue(),
				'clientId' : clientCmb.getValue()
			});
			store.load();
//							store.load(function(records,operation,success){
//								if(success){
//									me.populateWorkZone(rec.get('contractType'),0);
//								}
//							});
			me.populateWorkZone(cmb.getSelectedRecord().get('contractType'));
			//Searching the save button
			var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', cmb.up('tabpanel').getActiveTab())[0];
			if (saveBtn) {
				//enabling save button
				saveBtn.setDisabled(false);
			}
		}
	},
	populateWorkZone : function(contractType) {
//						var contractType = this.lookupReference('dspContractType');
//						var contractUnionCmb = this.lookupReference('contractUnoinLocalCmb');
		var workZoneStore = this.getStore('workZoneComboList');
		if (contractType) {
			// To populate WORK zone List based on UnionLocalId and contractType
			workZoneStore.getProxy().setExtraParams({
				'contractType' : contractType,
				'unionLocalId' : 0
			});
			workZoneStore.load();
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
//						this.populateWorkZone(cmb.getSelectedRecord().get('unionLocalId'));
//						if(cmb.getValue() != null){
//							this.populateWorkZone(rec.get('contractType'),cmb.getValue());
//						}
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
		this.currentForm = this.lookupReference('clientOtherPayCostCodeForm');
		this.currentGrid = this.lookupReference('clientOtherPayCostCodeGrid');
		var clientHeaderCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
		var contractNameCmb = this.lookupReference('contractComboForClientOtherPayCostCode');
		var formFieldValues = this.currentForm.getValues();
		formFieldValues.clientId = clientHeaderCmb.getValue();
		formFieldValues.contractId = contractNameCmb.getValue();
		
		formFieldValues.unionId = this.lookupReference('contractUnoinLocalCmb').getRawValue();
		formFieldValues.scheduleName = this.lookupReference('contractUnoinScheduleCmb').getSelectedRecord().get('scheduleName');
		formFieldValues.occupationCode = this.lookupReference('contractUnoinScheduleOccupationCmb').getSelectedRecord().get('occupationCode');
		formFieldValues.otherPayCode = this.lookupReference('otherPayDefinitionCmb').getRawValue();
		
		if(this.currentForm.isValid()){
			if (formFieldValues.clientOtherPayCostCodeId != null && formFieldValues.clientOtherPayCostCodeId != '') { // update the record
				this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, true);
			} else { // new record saving
				this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, false);
			}
		}
	},
	// used this viewmodel initialization function to disable
	// the save
	// button when
	// viewmodel is
	// initializing
	initViewModel : function(viewModel) {
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', this.getView())[0];
		if (saveBtn != undefined)
			saveBtn.setDisabled(true);
	}
});
