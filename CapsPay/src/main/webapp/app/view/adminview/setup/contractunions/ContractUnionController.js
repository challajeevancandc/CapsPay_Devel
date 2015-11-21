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
			this.lookupReference('formContractNameCombo').setDisabled(true);
			this.lookupReference('unionToCopyCombo').setDisabled(true);
			//this.lookupReference('unionLocalCombo').setDisabled(true);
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
			this.lookupReference('formContractNameCombo').setDisabled(false);
			this.lookupReference('unionToCopyCombo').setDisabled(false);
			this.lookupReference('unionLocalCombo').setDisabled(false);
			this.getMissingContractUnionLocalsByContractId(rec.get('contractId'),false);
		}
		else {
			//disabling move button
			moveBtn.setDisabled(true);
			this.lookupReference('formContractNameCombo').setDisabled(false);
			this.lookupReference('unionToCopyCombo').setDisabled(true);
			//this.lookupReference('unionLocalCombo').setDisabled(true);
			this.getMissingContractUnionLocalsByContractId(this.selectedContractUnion.get('contractId'),true);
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
	
	getMissingContractUnionLocalsByContractId : function(contractId,showSelectedUnionLocal){
		var me = this;
		// Get store from view model
		var unionLocalStore = this.getStore('missingContractUnionComboListByContractId');
		unionLocalStore.getProxy().setExtraParams({'contractId' : contractId});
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
			
			// find the copy button
			var copyBtn = Ext.ComponentQuery.query('button[text="Copy"]', this.getView())[0];
			// find the move button
			var moveBtn = Ext.ComponentQuery.query('button[text="Move"]', this.getView())[0];
			//disabling copy and move button
			copyBtn.setDisabled(true);
			moveBtn.setDisabled(true);
			this.lookupReference('formContractNameCombo').setDisabled(false);
			this.lookupReference('unionToCopyCombo').setDisabled(true);
			this.lookupReference('unionLocalCombo').setDisabled(false);
		}
	},
	//overriding save functionality
	onSaveBtnClick : function(btn) {
		this.currentForm = this.lookupReference('contractUnionForm');
		this.currentGrid = this.lookupReference('contractUnionGrid');
		
		var contractId = this.lookupReference('gridContractNameCombo').getValue();
		var formFieldValues = this.currentForm.getValues();
			formFieldValues.description= this.lookupReference('unionLocalCombo').getRawValue();
			formFieldValues.unionId = this.lookupReference('unionLocalCombo').getSelectedRecord().get('unionId');
		formFieldValues.contractId = contractId;
		//Mixin - function to save the form
		if (this.currentForm.isValid()) {
			if (formFieldValues.contractUnionId != null && formFieldValues.contractUnionId != '') { // update the record
				this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, true);
			} else { // new record saving
				this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, false);
			}
		}
	},
	//move button functionality
	onMoveBtnClick : function(btn){
		var me = this;
		var contractId = this.lookupReference('formContractNameCombo').getValue();
		var unionLocalId = this.selectedContractUnion.get('unionLocalId');
		//Mixin - function to save the form
		if(contractId != null && unionLocalId != null){
		Ext.Msg.show({
		    title:'Confirm?',
		    message: 'Are you sure you want to move this row to contract "'+ this.lookupReference('formContractNameCombo').getRawValue() + '"?',
		    buttons: Ext.Msg.YESNO,
		    icon: Ext.Msg.QUESTION,
		    fn: function(btn) {
		        if (btn === 'yes') {
		        	me.move(me);
		        }
		    }
		});
		}
	},
	move : function(me){
		me.currentForm = me.lookupReference('contractUnionForm');
		me.currentGrid = me.lookupReference('contractUnionGrid');
		var contractId = me.lookupReference('formContractNameCombo').getValue();
		var formFieldValues = me.currentForm.getValues();
		formFieldValues.contractId = contractId;
		if (this.isMoveValid()) {
			formFieldValues.unionLocalId = this.selectedContractUnion.get('unionLocalId');
			if (formFieldValues.contractUnionId != null && formFieldValues.contractUnionId != ''){
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true, true);
			}
		}
	},
	isMoveValid : function() {
		var unionLocalCombo = this.lookupReference('unionLocalCombo').getValue();
		if (unionLocalCombo == null) {
			Helper.showMessage('Error','You must select a Union Local before saving/moving',null,Ext.MessageBox.ERROR);
			return false;
		}
		return true;
	},
	//copy btn functionality
	onCopyBtnClick : function(btn){
		var me = this;
		me.currentGrid = this.lookupReference('contractUnionGrid');
		var record = me.currentGrid.getSelectionModel().getSelection()[0];
		var contractId = record.get('contractId');
		var contractIdTo = me.lookupReference('formContractNameCombo').getValue();
		var unionLocalIdTo = me.lookupReference('unionToCopyCombo').getValue();
		if(record == undefined){
			Helper.showMessage('Error','Please select record before copy', null, Ext.MessageBox.ERROR);
			return ;
		} else {
			if ((contractId > 0) && (contractId != contractIdTo) && (contractIdTo > 0) && (unionLocalIdTo > 0)) {
			// code to move record
				Ext.Msg.show({
				    title:'Confirm?',
				    message: 'Are you sure you want to copy this row to contract: "'+ this.lookupReference('formContractNameCombo').getRawValue() +"', union: '" + this.lookupReference('unionToCopyCombo').getSelection().get('unionId') +'"?',
				    buttons: Ext.Msg.YESNO,
				    icon: Ext.Msg.QUESTION,
				    fn: function(btn) {
				        if (btn === 'yes') {
				        	Helper.showProgressWin('Copying...','Please wait...');
				        	me.copy(me);
				        }
				    }
				});
			}
		}
	},
	
	copy : function(me) {
		var record = me.lookupReference('contractUnionGrid').getSelectionModel().getSelection()[0];
		if(record == undefined){
			Helper.showMessage('Error','Please select record before copy', null, Ext.MessageBox.ERROR);
			return ;
		} else {
			var params = {
					contractId : record.get('contractId'),
					unionLocalId : record.get('unionLocalId'),
					contractIdTo : me.lookupReference('formContractNameCombo').getValue(),
					unionLocalIdTo : me.lookupReference('unionToCopyCombo').getValue(),
					updateUser : Helper.getLoginUserId()
				};
			var serviceStore = Helper.getStoreObject('contractUnionController/copyUnion','CapsPay.model.setup.ContractUnion',params,false);
			serviceStore.load(function(records, operation,success) {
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
		this.resetFormFields(this.lookupReference(this.getView().formReference));
		this.lookupReference('formContractNameCombo').setDisabled(true);
		this.lookupReference('unionToCopyCombo').setDisabled(true);
	},
	
	initViewModel : function(viewModel) { //used this viewmodel initialization function to disable the save button when viewmodel is initializing
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', this.getView())[0];
		if (saveBtn != undefined)
			saveBtn.setDisabled(true);
		this.lookupReference('formContractNameCombo').setDisabled(true);
		this.lookupReference('unionToCopyCombo').setDisabled(true);
	}
});
