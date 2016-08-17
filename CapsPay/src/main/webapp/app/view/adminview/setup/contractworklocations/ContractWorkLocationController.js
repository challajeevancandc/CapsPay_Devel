/**
 * set up contract work locations detail view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.contractworklocations.ContractWorkLocationController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.setup-contractworklocations-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on respective button click
	 */
	mixins : ['CapsPay.util.CommonToolbarFunction'],

	onWorkLocationNameSelect : function(cmb, record, eOpts) {
		var me = this;
		me.lookupReference('txtLocationCode').setValue(record.get('locationCode'));
	},

	onContractNameSelect : function(cmb, rec, eOpts) {
		var me = this;
		me.resetFormFields(me.lookupReference('contractWorkLocationForm'));
		var store = me.getStore('setupContractWorkLocationList');
		// load contract hire location list based upon contract id
		Helper.getStoreRecordsBasedUponId(store, cmb);
		// Searching the save button
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', me.getView())[0];
		var refreshBtn = Ext.ComponentQuery.query('button[text="Refresh"]', this.getView())[0];
		if (saveBtn) {
			// enabling save button
			saveBtn.setDisabled(false);
		}
		if (refreshBtn != undefined) {
			refreshBtn.setDisabled(false);
		}
	},
	
	onAddAllLocationsBtnClick : function() {
		var me = this;
		// copyPreviousYear
		var contractCmb = me.lookupReference('gridContractWorkLocationCmb');
		var store = me.getStore('setupContractWorkLocationList');
		
		if (contractCmb.getValue() != null) {
			Ext.Msg.show({
				title : 'Confirm',
				msg : 'Are you sure you want to add all the locations to this Contract?',
				buttons : Ext.Msg.YESNO,
				icon : Ext.Msg.QUESTION,
				fn : function(btn) {
					if (btn === 'yes') {
						// Showing the progress bar
						store.getProxy().setExtraParams({
							'contractId' : contractCmb.getValue(),
							'isAddAllLocations' : 1,
							'updateUser' : Helper.getLoginUserId()
						});
						store.load();
					} else {
						return;
					}
				}
			});
		}
	},
	
	onRefreshBtnClick : function(btn) {
		
		var me = this;
		// copyPreviousYear
		var contractCmb = me.lookupReference('gridContractWorkLocationCmb');
		var store = me.getStore('setupContractWorkLocationList');

		// Showing the progress bar
		store.getProxy().setExtraParams({
			'contractId' : contractCmb.getValue(),
			'isAddAllLocations' : 0,
			'updateUser' : Helper.getLoginUserId()
		});
		store.load();
		me.resetFormFields(me.lookupReference('contractWorkLocationForm'));
		
		/*var me = this;
		var contractCmb = me.lookupReference('gridContractWorkLocationCmb');
		var store = me.getStore('setupContractWorkLocationList');
		
		var updateUser = Helper.getLoginUserId();
		if (projectCmb.getValue()) {
			me.lookupReference('contractWorkLocationGrid').getStore().clearFilter();
			var gridStore = me.lookupReference('contractWorkLocationGrid').getStore();
			gridStore.getProxy().setExtraParams({
				'contractId' : contractCmb.getValue(),
				'isCopyLocations' : false,
				'updateUser' : updateUser
			});
			gridStore.load();
		}
		me.clearFormsField();
		me.refreshCombosInView();*/
		
		/*var me = this;
		me.reloadGrid(me.lookupReference('contractWorkLocationGrid'), me.lookupReference('contractWorkLocationForm'));*/
	},
	// Saving/Updating the form
	onSaveBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('contractWorkLocationForm');
		me.currentGrid = me.lookupReference('contractWorkLocationGrid');
		var contractCmb = me.lookupReference('gridContractWorkLocationCmb');
		var formFieldValues = me.currentForm.getValues();
		formFieldValues.contractId = contractCmb.getValue();
		if (me.currentForm.isValid()) {
			if (formFieldValues.contractWorkLocationId != null && formFieldValues.contractWorkLocationId != '') { // update the record
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true);
			} else { // new record saving
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, false);
			}
		}
	},

	// used this viewmodel initialization function to disable the save button when viewmodel is initializing
	initViewModel : function(viewModel) {
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', this.getView())[0];
		if (saveBtn != undefined) {
			saveBtn.setDisabled(true);
		}
		/*
		 * var refreshBtn = Ext.ComponentQuery.query('button[text="Refresh"]', this.getView())[0]; if (refreshBtn != undefined){ refreshBtn.setDisabled(true); }
		 */
	}

});
