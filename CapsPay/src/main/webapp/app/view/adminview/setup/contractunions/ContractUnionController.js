/**
 * view controller of setup's contract-union detail view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.contractunions.ContractUnionController', {
	extend : 'Ext.app.ViewController',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on respective button click
	 */
	mixins : ['CapsPay.util.CommonToolbarFunction'],
	alias : 'controller.setup-contractunion-viewctrl',
	selectedContractUnion : null,

	onGridContractNameSelect : function(cmb, rec, eOpts) {
		var me = this;
		var store = this.getStore('setupContractUnionList');
		// load grid store(contract unions) based upon contract id
		Helper.getStoreRecordsBasedUponId(store, cmb);
		// find the save button
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', this.getView())[0];
		if (saveBtn) {
			// enabling save button
			saveBtn.setDisabled(false);
			me.lookupReference('formContractNameCombo').setDisabled(true);
			me.lookupReference('unionToCopyCombo').setDisabled(true);
			// this.lookupReference('unionLocalCombo').setDisabled(true);
		}
		me.lookupReference('contractUnionForm').reset();
	},
	onFormContractNameSelect : function(cmb, rec, eOpts) {
		var me = this;
		var contractId = me.lookupReference('formContractNameCombo').getValue();
		// find the move button
		var moveBtn = Ext.ComponentQuery.query('button[text="Move"]', me.getView())[0];
		var copyBtn = Ext.ComponentQuery.query('button[text="Copy"]', me.getView())[0];
		if (me.selectedContractUnion.get('contractId') != contractId) {
			// enabling move button
			moveBtn.setDisabled(false);
			copyBtn.setDisabled(false);
			me.lookupReference('formContractNameCombo').setDisabled(false);
			me.lookupReference('unionToCopyCombo').setDisabled(false);
			// me.lookupReference('unionLocalCombo').setDisabled(false);
			me.getMissingContractUnionLocalsByContractId(rec.get('contractId'), false);
		} else {
			// disabling move button
			moveBtn.setDisabled(true);
			me.lookupReference('formContractNameCombo').setDisabled(false);
			me.lookupReference('unionToCopyCombo').setDisabled(true);
			// this.lookupReference('unionLocalCombo').setDisabled(true);
			me.getMissingContractUnionLocalsByContractId(me.selectedContractUnion.get('contractId'), true);
		}
	},
	onFormUnionLocalSelect : function(cmb, rec, eOpts) {
		var me = this;
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', this.getView())[0];
		var unionLocalId = me.lookupReference('unionLocalCombo').getValue();
		if (unionLocalId) {
			saveBtn.setDisabled(false);
		} else {
			saveBtn.setDisabled(true);
		}
	},

	onUnionLocalSelect : function(cmb, rec, eOpts) {
		var me = this;
		var unionLocalId = me.lookupReference('unionToCopyCombo').getValue();
		// find the copy button
		var copyBtn = Ext.ComponentQuery.query('button[text="Copy"]', me.getView())[0];
		if (unionLocalId) {
			// enabling copy button
			copyBtn.setDisabled(false);
		} else {
			// disabling copy button
			copyBtn.setDisabled(true);
		}
	},

	getMissingContractUnionLocalsByContractId : function(contractId, showSelectedUnionLocal) {
		var me = this;
		// Get store from view model
		var unionLocalStore = me.getStore('missingContractUnionComboListByContractId');
		unionLocalStore.getProxy().setExtraParams({
			'contractId' : contractId
		});
		// load union local combo store based upon contract type
		unionLocalStore.load(function(records, operation, success) {
			if (success) {
				if (records.length > 0) {
					// set the first value in combo
					if (showSelectedUnionLocal) {
						me.lookupReference('unionToCopyCombo').setValue(me.selectedContractUnion.get('unionLocalId'));
					} else {
						me.lookupReference('unionToCopyCombo').setValue(unionLocalStore.first().data.unionLocalId);
					}
				}
			}
		});
	},
	// On Grid Data selection populate detail form
	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		var me = this;
		if (selectedRecord != undefined) {
			// store the selected contract union
			me.selectedContractUnion = selectedRecord;
			// Getting the current form object
			me.currentForm = me.lookupReference(me.getView().formReference);
			// load record in form
			me.currentForm.loadRecord(selectedRecord);
			// calling this mixin function to enable the toolbar
			// buttons like save/delete/duplicate
			me.enableButtonsOnRecordSelection(me.currentForm);

			// find the copy button
			var copyBtn = Ext.ComponentQuery.query('button[text="Copy"]', me.getView())[0];
			var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', me.getView())[0];
			// find the move button
			var moveBtn = Ext.ComponentQuery.query('button[text="Move"]', me.getView())[0];
			// disabling copy and move button
			copyBtn.setDisabled(true);
			moveBtn.setDisabled(true);
			saveBtn.setDisabled(true);
			me.lookupReference('formContractNameCombo').setDisabled(false);
			me.lookupReference('unionToCopyCombo').setDisabled(true);
			me.lookupReference('unionLocalCombo').setDisabled(true);
		}
	},
	// overriding save functionality
	onSaveBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('contractUnionForm');
		me.currentGrid = me.lookupReference('contractUnionGrid');
		var contractId = me.lookupReference('gridContractNameCombo').getValue();
		var formFieldValues = me.currentForm.getValues();
		formFieldValues.description = me.lookupReference('unionLocalCombo').getRawValue();
		formFieldValues.unionId = me.lookupReference('unionLocalCombo').getSelectedRecord().get('unionId');
		formFieldValues.contractId = contractId;
		formFieldValues.unionLocalId = me.lookupReference('unionLocalCombo').getValue();
		if (me.currentForm.isValid()) {
			if (formFieldValues.contractUnionId != null && formFieldValues.contractUnionId != '') { // update the record
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true);
			} else { // new record saving
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, false);
			}
		}
	},
	// move button functionality
	onMoveBtnClick : function(btn) {
		var me = this;
		var contractId = me.lookupReference('formContractNameCombo').getValue();
		var unionLocalId = me.selectedContractUnion.get('unionLocalId');
		// Mixin - function to save the form
		if (contractId != null && unionLocalId != null) {
			Ext.Msg.show({
				title : 'Confirm?',
				message : 'Are you sure you want to move this row to contract "' + me.lookupReference('formContractNameCombo').getRawValue() + '"?',
				buttons : Ext.Msg.YESNO,
				icon : Ext.Msg.QUESTION,
				fn : function(btn) {
					if (btn === 'yes') {
						me.move(me);
					}
				}
			});
		}
	},
	move : function(me) {
		me.currentForm = me.lookupReference('contractUnionForm');
		me.currentGrid = me.lookupReference('contractUnionGrid');
		var contractId = me.lookupReference('formContractNameCombo').getValue();
		var formFieldValues = me.currentForm.getValues();
		formFieldValues.contractId = contractId;
		if (this.isMoveValid()) {
			formFieldValues.unionLocalId = this.selectedContractUnion.get('unionLocalId');
			if (formFieldValues.contractUnionId != null && formFieldValues.contractUnionId != '') {
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true, true);
			}
		}
	},
	isMoveValid : function() {
		var unionLocalCombo = this.lookupReference('unionLocalCombo').getValue();
		if (unionLocalCombo == null) {
			Helper.showMessage('Error', 'You must select a Union Local before saving/moving', null, Ext.MessageBox.ERROR);
			return false;
		}
		return true;
	},
	// copy btn functionality
	onCopyBtnClick : function(btn) {
		var me = this;
		me.currentGrid = me.lookupReference('contractUnionGrid');
		var record = me.currentGrid.getSelectionModel().getSelection()[0];
		var contractId = record.get('contractId');
		var contractIdTo = me.lookupReference('formContractNameCombo').getValue();
		var unionLocalIdTo = me.lookupReference('unionToCopyCombo').getValue();
		if (record == undefined) {
			Helper.showMessage('Error', 'Please select record before copy', null, Ext.MessageBox.ERROR);
			return;
		} else {
			if ((contractId > 0) && (contractId != contractIdTo) && (contractIdTo > 0) && (unionLocalIdTo > 0)) {
				// code to move record
				Ext.Msg.show({
					title : 'Confirm?',
					message : 'Are you sure you want to copy this row to contract: "' + me.lookupReference('formContractNameCombo').getRawValue() + "', union: '" + me.lookupReference('unionToCopyCombo').getSelection().get('unionId') + '"?',
					buttons : Ext.Msg.YESNO,
					icon : Ext.Msg.QUESTION,
					fn : function(btn) {
						if (btn === 'yes') {
							Helper.showProgressWin('Copying...', 'Please wait...');
							me.copy(me);
						}
					}
				});
			}
		}
	},

	onRefreshBtnClick : function(btn) {
		var me = this;
		me.reloadGrid(me.lookupReference('contractUnionGrid'), me.lookupReference('contractUnionForm'));
	},

	copy : function(me) {
		var record = me.lookupReference('contractUnionGrid').getSelectionModel().getSelection()[0];
		if (record == undefined) {
			Helper.showMessage('Error', 'Please select record before copy', null, Ext.MessageBox.ERROR);
			return;
		} else {
			var params = {
				contractId : record.get('contractId'),
				unionLocalId : record.get('unionLocalId'),
				contractIdTo : me.lookupReference('formContractNameCombo').getValue(),
				unionLocalIdTo : me.lookupReference('unionToCopyCombo').getValue(),
				updateUser : Helper.getLoginUserId()
			};
			var serviceStore = Helper.getStoreObject('contractUnionController/copyUnion', 'CapsPay.model.setup.ContractUnion', params, false);
			serviceStore.load(function(records, operation, success) {
				if (success) {
					Ext.MessageBox.hide();
					me.lookupReference('formContractNameCombo').setValue(record.get('contractId'));
					me.lookupReference('unionToCopyCombo').clearValue();
				} else {
					Ext.MessageBox.hide();
				}
			});
		}
	},

	// Reseting the form
	onClearBtnClick : function(btn) {
		var me = this;
		me.resetFormFields(me.lookupReference(me.getView().formReference));
		me.lookupReference('formContractNameCombo').setDisabled(true);
		me.lookupReference('unionToCopyCombo').setDisabled(true);
		me.lookupReference('unionLocalCombo').setDisabled(false);
	},

	initViewModel : function(viewModel) { // used this viewmodel initialization function to disable the save button when viewmodel is initializing
		var me = this;
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', me.getView())[0];
		if (saveBtn != undefined)
			saveBtn.setDisabled(true);
		me.lookupReference('formContractNameCombo').setDisabled(true);
		me.lookupReference('unionToCopyCombo').setDisabled(true);
	},
	onDeleteBtnClick: function(btn){
				var me = this;
					me.currentForm = me.lookupReference('contractUnionForm');
					me.currentGrid = me.lookupReference('contractUnionGrid');
		var formFieldValues = me.currentGrid.getSelectionModel().getSelection();
		var deleteList = [];
		for (var i = 0; i < formFieldValues.length; i++ ) {
			var dltList = {};
			dltList.contractUnionId=formFieldValues[i].get('contractUnionId');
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
											me.deleteContractUnionrecords(deleteList);
									}
								}
							});
				} catch (ex) {
					Ext.MessageBox.hide();
					Ext.Msg.alert('Status', 'Exception: ' + ex.Message);
				}
	},
	deleteContractUnionrecords :  function(formFieldValues) {
					var me = this;
					me.currentForm = me.lookupReference('contractUnionForm');
					me.currentGrid = me.lookupReference('contractUnionGrid');
		Ext.Ajax.setTimeout(600000);
		Ext.Ajax.request({
			url : 'contractUnionController/deleteContractUnion',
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
