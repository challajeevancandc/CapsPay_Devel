/**
 * set up contract hire locations detail view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.contracthirelocations.ContractHireLocationController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.setup-contracthirelocations-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on respective button click
	 */
	mixins : ['CapsPay.util.CommonToolbarFunction'],

	onHireLocationNameSelect : function(cmb, record, eOpts) {
		this.lookupReference('txtHireLocationCode').setValue(record.get('hireLocationCode'));
	},

	onContractSelect : function(cmb, rec, eOpts) {
		var me = this;
		me.resetFormFields(me.lookupReference('contractHireLocationForm'));
		var store = this.getStore('setupContractHireLocationsList');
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
	
	onAddAllLocationsBtnClick : function () {
		var me = this;
		// copyPreviousYear
		var contractCmb = me.lookupReference('contractNameCombo');
		var store = me.getStore('setupContractHireLocationsList');
		
		if (contractCmb.getValue() != null) {
			Ext.Msg.show({
				title : 'Confirm',
				msg : 'Are you sure you want to add all hire locations to this Contract?',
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
		/*var contractCmb = me.lookupReference('contractNameCombo');
		var store = me.getStore('setupContractHireLocationsList');

		// Showing the progress bar
		store.getProxy().setExtraParams({
			'contractId' : contractCmb.getValue(),
			'isAddAllLocations' : 0,
			'updateUser' : Helper.getLoginUserId()
		});
		store.load();
		me.resetFormFields(me.lookupReference('contractHireLocationForm'));*/
	
		me.reloadGrid(me.lookupReference('contractHireLocationGrid'), me.lookupReference('contractHireLocationForm'));
	},

	// Saving/Updating the form
	onSaveBtnClick : function(btn) {
		this.currentForm = this.lookupReference('contractHireLocationForm');
		this.currentGrid = this.lookupReference('contractHireLocationGrid');
		var contractCmb = this.lookupReference('contractNameCombo');
		var formFieldValues = this.currentForm.getValues();
		formFieldValues.contractId = contractCmb.getValue();
		if (this.currentForm.isValid()) {
			if (formFieldValues.contractHireLocationId != null && formFieldValues.contractHireLocationId != '') { // update the record
				this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, true);
			} else { // new record saving
				this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, false);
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
					me.currentForm = me.lookupReference('contractHireLocationForm');
					me.currentGrid = me.lookupReference('contractHireLocationGrid');
		var formFieldValues = me.currentGrid.getSelectionModel().getSelection();
		var deleteList = [];
		for (var i = 0; i < formFieldValues.length; i++ ) {
			var dltList = {};
			dltList.contractHireLocationId=formFieldValues[i].get('contractHireLocationId');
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
											me.deleteContractHireLocationrecords(deleteList);
									}
								}
							});
				} catch (ex) {
					Ext.MessageBox.hide();
					Ext.Msg.alert('Status', 'Exception: ' + ex.Message);
				}
	},
	deleteContractHireLocationrecords :  function(formFieldValues) {
					var me = this;
					me.currentForm = me.lookupReference('contractHireLocationForm');
					me.currentGrid = me.lookupReference('contractHireLocationGrid');
		Ext.Ajax.setTimeout(600000);
		Ext.Ajax.request({
			url : 'contractHireLocationController/deleteContractHireLocation',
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
