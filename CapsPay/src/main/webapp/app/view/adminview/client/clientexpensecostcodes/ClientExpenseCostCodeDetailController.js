/**
 * Client - Client Expense Cost Code detail ViewController.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.client.clientexpensecostcodes.ClientExpenseCostCodeDetailController',{
	extend : 'Ext.app.ViewController',
	/*
	 * this mixin provides the save/delete/update/clear/refresh
	 * functionality on respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	alias : 'controller.client-clientexpensecostcodedetail-viewctrl',

	onContractSelect : function(cmb, rec, eOpts) {
		var me = this;
		//clear dependent combo store
		me.clearComboStore(true, true, true, true);
		var contractNameCmb = this.lookupReference('contractComboForClientExpenseCostCode');
		var clientCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
		var unionLocalStore = this.getStore('contractUnionComboListByContractId');
		var store = this.getStore('clientExpenseCostCodeMappingList');
		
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
		//clear dependent combo store
		me.clearComboStore(false, true, true, false);
		var contractUnionCmb = this.lookupReference('contractUnoinLocalCmb');
		var contractUnionScheduleStore = this.getStore('contractUnionScheduleComboListByUnionId');
		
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
		var contractUnionScheduleCmb = this.lookupReference('contractUnoinScheduleCmb');
		var contractUnionScheduleOccStore = this.getStore('contractUnionScheduleOccupationComboListByScheduleId');
		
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
		me.onContractSelect(me.lookupReference('contractComboForClientExpenseCostCode'));
		me.lookupReference('clientExpenseCostCodeForm').reset();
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
		this.currentForm = this.lookupReference('clientExpenseCostCodeForm');
		this.currentGrid = this.lookupReference('clientExpenseCostCodeGrid');
		var clientHeaderCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
		var contractNameCmb = this.lookupReference('contractComboForClientExpenseCostCode');
		var formFieldValues = this.currentForm.getValues();
		formFieldValues.clientId = clientHeaderCmb.getValue();
		formFieldValues.contractId = contractNameCmb.getValue();
		formFieldValues.unionId = this.lookupReference('contractUnoinLocalCmb').getRawValue();
		formFieldValues.scheduleName = this.lookupReference('contractUnoinScheduleCmb').getRawValue();
		formFieldValues.occupationCode = this.lookupReference('contractUnoinScheduleOccupationCmb').getValue();
		formFieldValues.expenseCode = this.lookupReference('expenseDefinitionCmb').getRawValue();
		if(this.currentForm.isValid() && this.isValidContent()){
			if (formFieldValues.clientExpenseCostCodeId != null && formFieldValues.clientExpenseCostCodeId != '') { // update the record
				this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, true);
			} else { // new record saving
				this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, false);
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
