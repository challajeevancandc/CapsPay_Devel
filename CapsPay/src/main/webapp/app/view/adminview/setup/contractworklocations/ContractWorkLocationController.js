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
		} else {
			Helper.showMessage('Error', 'Please select contract first.', null, Ext.MessageBox.ERROR);
		}
	},
	
	onRefreshBtnClick : function(btn) {
		var me = this;
		// copyPreviousYear
		/*var contractCmb = me.lookupReference('gridContractWorkLocationCmb');
		var store = me.getStore('setupContractWorkLocationList');

		// Showing the progress bar
		store.getProxy().setExtraParams({
			'contractId' : contractCmb.getValue(),
			'isAddAllLocations' : 0,
			'updateUser' : Helper.getLoginUserId()
		});
		store.load();
		me.resetFormFields(me.lookupReference('contractWorkLocationForm'));*/
		me.reloadGrid(me.lookupReference('contractWorkLocationGrid'), me.lookupReference('contractWorkLocationForm'));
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
	},
	onDeleteBtnClick: function(btn){
				var me = this;
					me.currentForm = me.lookupReference('contractWorkLocationForm');
					me.currentGrid = me.lookupReference('contractWorkLocationGrid');
		var formFieldValues = me.currentGrid.getSelectionModel().getSelection();
		var deleteList = [];
		for (var i = 0; i < formFieldValues.length; i++ ) {
			var dltList = {};
			dltList.contractWorkLocationId=formFieldValues[i].get('contractWorkLocationId');
			dltList.deleted=1;
			deleteList.push(dltList);
		}

			try {Ext.Msg.show({
								title : 'Delete Record',
								message : 'Are you sure want to delete selected Records?',
								buttons : Ext.Msg.YESNO,
								fn : function(btn) {
									if (btn === 'yes') {
										Helper.showProgressWin('Deleting Records...', 'Please wait...');
											me.deleteContractWorkLocationrecords(deleteList);
									}
								}
							});
				} catch (ex) {
					Ext.MessageBox.hide();
					Ext.Msg.alert('Status', 'Exception: ' + ex.Message);
				}
	},
	deleteContractWorkLocationrecords :  function(formFieldValues) {
					var me = this;
					me.currentForm = me.lookupReference('contractWorkLocationForm');
					me.currentGrid = me.lookupReference('contractWorkLocationGrid');
		Ext.Ajax.setTimeout(600000);
		Ext.Ajax.request({
			url : 'contractWorkLocationController/deleteContractWorkLocation',
			timeout : 600000, // 120 seconds
			method : 'POST',
			jsonData : formFieldValues,
			success : function(response) {
				Ext.Msg.alert('Success', response.responseText);
				me.onRefreshBtnClick();
			},
			failure : function(response) {
				Ext.MessageBox.hide();
				if (response.responseText) {
					Ext.Msg.alert('Error', response.responseText);
				}
			}
		});
	},
	
});
