/**
 * Admin's rules - Fringe Rule Assignment view controller
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.rules.fringeruleassignment.FringeRuleAssignmentController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.rules-fringeruleassignment-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on
	 * respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	onFringeRuleSelect : function(field, newValue, oldValue) {
		this.lookupReference('dspDescription').setValue(field.getSelectedRecord().get('fringeCode'));
	},
	onContractNameSelect : function(cmb, rec, eOpts) {
		var me = this;
		var contractNameCmb = this.lookupReference('contractComboForFringeRuleAssignment');
		//var clientCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
		this.lookupReference('txtContractType').setValue(rec.get('contractType'));
		var unionLocalStore = this.getStore('contractUnionComboListByContractId');
		var store = this.getStore('fringeRuleAssignmentList');
		
		if (contractNameCmb.getValue()) {
			// To populate Union Local Combo based on contractID
			unionLocalStore.getProxy().setExtraParams({
				'contractId' : contractNameCmb.getValue()
			});
			unionLocalStore.load(function(records,operation,success){
				if(success){
					if(unionLocalStore.getCount() == 1){
						var selectedRecord = unionLocalStore.getAt(0);
						var unionCombo = me.lookupReference('contractUnoinLocalCmb');
						unionCombo.select(selectedRecord);
						unionCombo.fireEvent('select',unionCombo,selectedRecord);
					}
				}
			});
			if(isGridListReload) {
				store.removeAll();
				store.getProxy().setExtraParams({
					'contractId' : contractNameCmb.getValue()
				});
				store.load();
			}
		/*	store.getProxy().setExtraParams({
				'contractId' : contractNameCmb.getValue()
			});
			store.load();*/
			me.populateWorkZone(cmb.getSelectedRecord().get('contractType'));
			//Searching the save button
			var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', cmb.up('tabpanel').getActiveTab())[0];
			if (saveBtn) {
				//enabling save button
				saveBtn.setDisabled(false);
			}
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
	onContractUnionLocalScheduleSelect : function(cmb, rec, eOpts) {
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
	onDayTypeSelect : function(cmb, rec,eOpts) {
//		var dayTypeCmb = this.lookupReference('dayTypeCmb');
		var workStatusStore = this.getStore('dayTypeStatusComboList');
		var dayTypeCmb = this.lookupReference('dayTypeCmb');
		var contractType = this.lookupReference('txtContractType');
		if (contractType) {
			// To populate WORK zone List based on UnionLocalId and contractType
			workStatusStore.getProxy().setExtraParams({
				'contractType' : contractType.getValue(),
				'workStatus' : dayTypeCmb.getValue()
			});
			workStatusStore.load();
		}
	},
	// Refreshing the grid data
	onRefreshBtnClick : function(btn) {
		if(this.lookupReference('contractComboForFringeRuleAssignment').getRawValue().trim() == "") {
			var gridStore = this.lookupReference('fringeRuleAssignmentGrid').getStore();
			gridStore.getProxy().setExtraParams({});
		}
		this.reloadGrid(this.lookupReference(this.getView().gridReference),	this.lookupReference(this.getView().formReference));
	},
	//saving/updating the form
	onSaveBtnClick : function(btn) {
		this.currentForm = this.lookupReference('fringeRuleAssignmentForm');
		this.currentGrid = this.lookupReference('fringeRuleAssignmentGrid');
		
		var contractId = this.lookupReference('contractComboForFringeRuleAssignment').getValue();
		var formFieldValues = this.currentForm.getValues();
		formFieldValues.unionId = this.lookupReference('contractUnoinLocalCmb').getRawValue();
		formFieldValues.scheduleName = this.lookupReference('contractUnoinScheduleCmb').getRawValue();
		formFieldValues.occupationCode = this.lookupReference('scheduleOccupationCmb').getRawValue();
		
		formFieldValues.contractId = contractId;
		// update the record
		if (formFieldValues.fringeRuleAssignmentId != null && formFieldValues.fringeRuleAssignmentId != '') { 
			this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, true);
		} else { // new record saving
			this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, false);
		}
	},
	// used this viewmodel initialization function to disable the save
	// button when viewmodel is initializing
	initViewModel : function(viewModel) {
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', this.getView())[0];
		if (saveBtn != undefined)
			saveBtn.setDisabled(true);
	}

});
