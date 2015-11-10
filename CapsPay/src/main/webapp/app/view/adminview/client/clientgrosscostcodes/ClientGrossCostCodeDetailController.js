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
	selectedGridRecord : null,
	populateClientGrossCostCodeListBasedUponClient : function() {
		var clientCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
		var clientGrossCostCodeListStore = this.getStore('clientGrossCostCodeMappingList');
		// load cost group combo based on eor selection header combo
		Helper.getStoreRecordsBasedUponId(clientGrossCostCodeListStore, clientCmb);
	},
	onContractSelect : function(cmb, rec, eOpts) {
		var me = this;
		me.clearComboStore();
		var contractNameCmb = me.lookupReference('contractNameCmb');
		var unionLocalStore = me.getStore('contractUnionComboListByContractId');
		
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
			
		}
	},
	
	// On Grid Data selection populate detail form
	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		if (selectedRecord != undefined) {
			this.selectedGridRecord = selectedRecord;
			//Getting the current form object
			this.currentForm = this.lookupReference(this.getView().formReference);
			// load record in form
			this.currentForm.loadRecord(selectedRecord);
			// calling this mixin function to enable the toolbar
			// buttons like save/delete/duplicate
			this.enableButtonsOnRecordSelection(this.currentForm);
		}
	},
	
	loadComboStore : function(){
		
	},
	
	onContractUnionLocalSelect : function(cmb, rec, eOpts) {
		debugger;
		var me = this;
		var contractUnionCmb = me.lookupReference('contractUnoinLocalCmb');
		var contractUnionScheduleStore = me.getStore('contractUnionScheduleComboListByUnionId');
		
		if (contractUnionCmb.getValue()) {
			// To populate Contract Union Schedule List based on UnionLocalId
			contractUnionScheduleStore.getProxy().setExtraParams({
				'contractUnionId' : contractUnionCmb.getValue()
			});
			contractUnionScheduleStore.load(function(records,operation,success){
				if(success){
					debugger;
					if(contractUnionScheduleStore.getCount() == 1){
						me.lookupReference('contractUnoinScheduleCmb').select(contractUnionScheduleStore.getAt(0));
					}
				}
			}
			);
		}
	},
	onContractUnionLocalScheduleSelect : function(cmb, rec,eOpts) {
		var me = this;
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
	
	clearComboStore : function() {
		var me = this;
		var unionLocalStore = me.getStore('contractUnionComboListByContractId');
		unionLocalStore.removeAll();
		me.lookupReference('contractUnoinLocalCmb').clearValue();
		//me.lookupReference('contractUnoinLocalCmb').setValue('');
		var contractUnionScheduleStore = me.getStore('contractUnionScheduleComboListByUnionId');
		contractUnionScheduleStore.removeAll();
		me.lookupReference('contractUnoinScheduleCmb').clearValue();
		//me.lookupReference('contractUnoinScheduleCmb').setValue('');
		var contractUnionScheduleOccStore = me.getStore('contractUnionScheduleOccupationComboListByScheduleId');
		contractUnionScheduleOccStore.removeAll();
		me.lookupReference('contractUnoinScheduleOccupationCmb').clearValue();
		//me.lookupReference('contractUnoinScheduleOccupationCmb').setValue('');
	},
	
	onSaveBtnClick : function(btn) {
		var me = this;
		me.selectedGridRecord = null;
		me.currentForm = me.lookupReference('clientGrossCostCodeForm');
		me.currentGrid = me.lookupReference('clientGrossCostCodeGrid');
		var clientHeaderCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
		var formFieldValues = me.currentForm.getValues();
		formFieldValues.clientId = clientHeaderCmb.getValue();
		
		formFieldValues.contractName = me.lookupReference('contractNameCmb').getRawValue();
		formFieldValues.unionId = me.lookupReference('contractUnoinLocalCmb').getRawValue();
		formFieldValues.scheduleName = me.lookupReference('contractUnoinScheduleCmb').getSelectedRecord().get('scheduleName');
		formFieldValues.occupationCode = me.lookupReference('contractUnoinScheduleOccupationCmb').getSelectedRecord().get('occupationCode');
		
		if(me.currentForm.isValid()) {
			if (formFieldValues.ClientGrossCostCodeId != null && formFieldValues.ClientGrossCostCodeId != '') { // update the record
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true);
			} else { // new record saving
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, false);
			}
		}
	}
});
