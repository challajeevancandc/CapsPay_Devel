/**
 * view controller of setup's contract-union detail view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.contractunions.ContractUnionController', {
	extend : 'Ext.app.ViewController',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on
	 * respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	alias : 'controller.setup-contractunion-viewctrl',
	selectedContractUnion : null,
	onGridContractNameSelect : function(cmb, rec, eOpts) {
		var store = this.getStore('setupContractUnionList');
		//load grid store(contract unions) based upon contract id
		Helper.getStoreRecordsBasedUponId(store, cmb);
		//find the save button
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', this.getView())[0];
		if (saveBtn) {
			//enabling save button
			saveBtn.setDisabled(false);
		}
		this.lookupReference('contractUnionForm').reset();
	},
	onFormContractNameSelect : function(cmb, rec, eOpts){
		var contractId = this.lookupReference('formContractNameCombo').getValue();
		//find the move button
		var moveBtn = Ext.ComponentQuery.query('button[text="Move"]', this.getView())[0];
		if(this.selectedContractUnion.get('contractId') != contractId){
			//enabling move button
			moveBtn.setDisabled(false);
			this.getUnionLocalsByContractType(rec.get('contractType'),false);
		}
		else{
			//disabling move button
			moveBtn.setDisabled(true);
			this.getUnionLocalsByContractType(this.selectedContractUnion.get('contractType'),true);
		}
	},
	
	onUnionLocalSelect : function(cmb,rec,eOpts){
		var unionLocalId = this.lookupReference('unionToCopyCombo').getValue();
		// find the copy button
		var copyBtn = Ext.ComponentQuery.query('button[text="Copy"]', this.getView())[0];
		if(this.selectedContractUnion.get('unionLocalId') != unionLocalId) {
			//enabling copy button
			copyBtn.setDisabled(false);
		}
		else {
			//disabling copy button
			copyBtn.setDisabled(true);
		}
	},
	
	getUnionLocalsByContractType : function(contractType,showSelectedUnionLocal){
		var me = this;
		// Get store from view model
		var unionLocalStore = this.getStore('unionLocalComboListByContractType');
		unionLocalStore.getProxy().setExtraParams({'contractType' : contractType});
		//load union local combo store based upon contract type
		unionLocalStore.load(function(records,operation,success){
			if(success) {
				if(records.length > 0){
					// set the first value in combo
					if(showSelectedUnionLocal){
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
		if (selectedRecord != undefined) {
			// store the selected contract union
			this.selectedContractUnion = selectedRecord;
			//Getting the current form object
			this.currentForm = this.lookupReference(this.getView().formReference);
			// load record in form
			this.currentForm.loadRecord(selectedRecord);
			// calling this mixin function to enable the toolbar
			// buttons like save/delete/duplicate
			this.enableButtonsOnRecordSelection(this.currentForm);
		}
	},
	//overriding save functionality
	onSaveBtnClick : function(btn) {
		debugger;
		this.currentForm = this.lookupReference('contractUnionForm');
		this.currentGrid = this.lookupReference('contractUnionGrid');
		
		var contractId = this.lookupReference('gridContractNameCombo').getValue();
		var formFieldValues = this.currentForm.getValues();
		formFieldValues.contractId = contractId;
		//Mixin - function to save the form
		if(this.currentForm.isValid()){
		if (formFieldValues.contractUnionId != null && formFieldValues.contractUnionId != '') { // update the record
			this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, true);
		} else { // new record saving
			this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, false);
		}
		}
	},
	onMoveBtnClick : function(btn){
		debugger;
		this.currentForm = this.lookupReference('contractUnionForm');
		this.currentGrid = this.lookupReference('contractUnionGrid');
		
		var contractId = this.lookupReference('formContractNameCombo').getValue();
		var unionLocalId = this.selectedContractUnion.get('unionLocalId');
		var formFieldValues = this.currentForm.getValues();
		formFieldValues.contractId = contractId;
		formFieldValues.unionLocalId = this.selectedContractUnion.get('unionLocalId');
		formFieldValues.contractUnionId = null;
		//Mixin - function to save the form
		if(contractId != null && unionLocalId != null){
		// code to move record
		this.showConfirmation('Are you sure you want to move this row to contract "'+ this.lookupReference('formContractNameCombo').getRawValue() + '"?', 'Confirm?',Helper.COPY_OPERATION,
				this.currentGrid,this.currentForm, formFieldValues);
		}
	},
	onCopyBtnClick : function(btn){
		debugger;
		this.currentForm = this.lookupReference('contractUnionForm');
		this.currentGrid = this.lookupReference('contractUnionGrid');
		
		var contractId = this.lookupReference('formContractNameCombo').getValue();
		var unionLocalId = this.lookupReference('unionToCopyCombo').getValue();
		var formFieldValues = this.currentForm.getValues();
		formFieldValues.contractId = contractId;
		formFieldValues.unionLocalId = unionLocalId;
		formFieldValues.contractUnionId = null;
		//Mixin - function to save the form
		if(contractId != null && unionLocalId != null){
		// code to move record
		this.showConfirmation('Are you sure you want to copy this row to contract: "'+ this.lookupReference('formContractNameCombo').getRawValue() +"', union: '" + this.lookupReference('unionToCopyCombo').getSelection().get('unionId') +'"?', 'Confirm?',Helper.COPY_OPERATION,
					this.currentGrid,this.currentForm, formFieldValues);
		}
	},
	initViewModel : function(viewModel) { //used this viewmodel initialization function to disable the save button when viewmodel is initializing
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', this.getView())[0];
		if (saveBtn != undefined)
			saveBtn.setDisabled(true);
	}
});
