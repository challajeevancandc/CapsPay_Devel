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
		me.clearComboStore(true, true, true, true);
		var contractNameCmb = me.lookupReference('contractComboForClientOtherPayCostCode');
		var clientCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
		var unionLocalStore = me.getStore('contractUnionComboListByContractId');
		var store = me.getStore('clientOtherPayCostCodeMappingList');
		
		if (contractNameCmb.getValue()) {
			// To populate Union Local Combo based on contractID
			unionLocalStore.getProxy().setExtraParams({
				'contractId' : contractNameCmb.getValue()
			});
			unionLocalStore.load(function(records,operation,success){
				if(success){
					if(unionLocalStore.getCount() == 1){
						me.lookupReference('contractUnoinLocalCmb').select(unionLocalStore.getAt(0));
					}
				}
			});
			
			store.getProxy().setExtraParams({
				'contractId' : contractNameCmb.getValue(),
				'clientId' : clientCmb.getValue()
			});
			store.load();
			me.populateWorkZone(cmb.getSelectedRecord().get('contractType'));
			// Searching the save button
			var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', this.getView())[0];
			var refreshBtn = Ext.ComponentQuery.query('button[text="Refresh"]', this.getView())[0];
			if (saveBtn) {
				// enabling save button
				saveBtn.setDisabled(false);
			}
			if (refreshBtn) {
				// enabling refresh button
				refreshBtn.setDisabled(false);
			}
		}
	},
	populateWorkZone : function(contractType) {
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
		var me = this;
		me.clearComboStore(false, true, true, false);
		var contractUnionCmb = me.lookupReference('contractUnoinLocalCmb');
		var contractUnionScheduleStore = me.getStore('contractUnionScheduleComboListByUnionId');
		
		if (contractUnionCmb.getValue()) {
			// To populate Contract Union Schedule List based on UnionLocalId
			contractUnionScheduleStore.getProxy().setExtraParams({
				'contractUnionId' : contractUnionCmb.getValue()
			});
			contractUnionScheduleStore.load(function(records,operation,success){
				if(success){
					if(contractUnionScheduleStore.getCount() == 1){
						me.lookupReference('contractUnoinScheduleCmb').select(contractUnionScheduleStore.getAt(0));
					}
				}
			});
		}
	},
	onContractUnionLocalScheduleSelect : function(cmb, rec,eOpts) {
		var me = this;
		me.clearComboStore(false, false, true, false);
		var contractUnionScheduleCmb = me.lookupReference('contractUnoinScheduleCmb');
		var contractUnionScheduleOccStore = me.getStore('contractUnionScheduleOccupationComboListByScheduleId');
		
		if (contractUnionScheduleCmb.getValue()) {
			// To populate Contract Union Schedule Occupation List based on scheduleId
			contractUnionScheduleOccStore.getProxy().setExtraParams({
				'contractUnionScheduleId' : contractUnionScheduleCmb.getValue()
			});
			contractUnionScheduleOccStore.load( function(records,operation,success){
				if(success){
					if(contractUnionScheduleOccStore.getCount() == 1){
						me.lookupReference('contractUnoinScheduleOccupationCmb').select(contractUnionScheduleOccStore.getAt(0));
					}
				}
			});
		}
	},
	
	// Refreshing the grid data
	onRefreshBtnClick : function(btn) {
		var me = this;
		me.onContractSelect(me.lookupReference('contractComboForClientOtherPayCostCode'));
		me.lookupReference('clientOtherPayCostCodeForm').reset();
	},
			
	clearComboStore : function(isUnion, isSchedule, isOccCode, isWorkZone) {
		var me = this;
		if(isUnion){
			var unionLocalStore = me.getStore('contractUnionComboListByContractId');
			unionLocalStore.removeAll();
			me.lookupReference('contractUnoinLocalCmb').clearValue();
		}
		if(isSchedule){
			var contractUnionScheduleStore = me.getStore('contractUnionScheduleComboListByUnionId');
			contractUnionScheduleStore.removeAll();
			me.lookupReference('contractUnoinScheduleCmb').clearValue();
		}
		if(isOccCode){
			var contractUnionScheduleOccStore = me.getStore('contractUnionScheduleOccupationComboListByScheduleId');
			contractUnionScheduleOccStore.removeAll();
			me.lookupReference('contractUnoinScheduleOccupationCmb').clearValue();
		}
		if(isWorkZone){
			var workZoneStore = me.getStore('workZoneComboList');
			workZoneStore.removeAll();
			me.lookupReference('workZoneCmb').clearValue();
		}
	},
	
	// Saving/Updating the form
	onSaveBtnClick : function(btn) {
		var me = this;
		this.currentForm = me.lookupReference('clientOtherPayCostCodeForm');
		me.currentGrid = me.lookupReference('clientOtherPayCostCodeGrid');
		var clientHeaderCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
		var contractNameCmb = me.lookupReference('contractComboForClientOtherPayCostCode');
		var formFieldValues = me.currentForm.getValues();
		formFieldValues.clientId = clientHeaderCmb.getValue();
		formFieldValues.contractId = contractNameCmb.getValue();
		
		formFieldValues.unionId = me.lookupReference('contractUnoinLocalCmb').getRawValue();
		formFieldValues.scheduleName = me.lookupReference('contractUnoinScheduleCmb').getRawValue();
		formFieldValues.occupationCode = me.lookupReference('contractUnoinScheduleOccupationCmb').getValue();
		formFieldValues.otherPayCode = me.lookupReference('otherPayDefinitionCmb').getRawValue();
		
		if(me.currentForm.isValid() && this.isValidContent()){
			if (formFieldValues.clientOtherPayCostCodeId != null && formFieldValues.clientOtherPayCostCodeId != '') { // update the record
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true);
			} else { // new record saving
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, false);
			}
		}
	},
	
	isValidContent : function() {
		if (this.lookupReference('contractUnoinScheduleOccupationCmb').getRawValue().trim().length > 0) {
			if ((this.lookupReference('contractUnoinLocalCmb').getRawValue().length < 0) || (this.lookupReference('contractUnoinScheduleCmb').getRawValue().length < 0)) {
				Helper.showMessage('Error','If you select an occ code, you must select both the union and schedule before saving.',null,Ext.MessageBox.ERROR);
				return false;
			}
		}
		return true;
	},
	
	// used this viewmodel initialization function to disable
	// the save
	// button when
	// viewmodel is
	// initializing
	initViewModel : function(viewModel) {
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', this.getView())[0];
		var refreshBtn = Ext.ComponentQuery.query('button[text="Refresh"]', this.getView())[0];
		if (saveBtn != undefined) {
			saveBtn.setDisabled(true);
		}
		if (refreshBtn != undefined) {
			refreshBtn.setDisabled(true);
		}
	}
});
