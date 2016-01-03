/**
 * Admin's rules - Fringe Rule Lines view controller
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.rules.fringerulelines.FringeRuleLinesController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.rules-fringerulelines-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on
	 * respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	
	requires : ['CapsPay.view.adminview.rules.fringerulelines.FringeVendorSearchWindow', 'CapsPay.model.rules.FringeRuleLineDetail'],
	
	formFieldValues : '',
	fringeLineId : null,
	currentEffectiveDate : null,
	
	renderTrackingKeysField : function() {
		var me = this;
		Helper.setTrackingKeys(me);
	},
	
	onFringeRuleSelect : function(cmb, rec, eOpts) {
		//reset the view fields
		var me = this;
		me.resetFormFields(me.lookupReference('fringeRuleLinesForm'));
		var fringeRuleId = me.lookupReference('gridFringeRuleCmb');
		var fringeLineStore = me.getStore('fringeRuleLinesList');
		if (fringeRuleId.getValue()) {
			// To populate Union Local Combo based on contractID
			fringeLineStore.getProxy().setExtraParams({
				'fringeRuleId' : fringeRuleId.getValue()
			});
			fringeLineStore.load();
		}
	},
	
	onEffectiveDateSelect : function(combo, record, eOpts){
		//Helper.showProgressWin('Loading...','Please wait...');
		this.lookupReference('effectiveDate').setValue(record.get('effectiveDate'));
		this.fetchFringeRuleLineDetail(this.fringeLineId, record.get('effectiveDate').toString());
		this.currentEffectiveDate = record.get('effectiveDate');//Ext.util.Format.date(new Date(record.get('effectiveDate')), Helper.getDefaultDateFormat());
	},
	
	// On Grid Data selection populate detail form
	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		if (selectedRecord != undefined) {
			//Helper.showProgressWin('Loading...','Please wait...');
			var me =  this;
			// store fringeLineId
			this.fringeLineId = selectedRecord.get('fringeLineId');
			//Getting the current form object
			this.currentForm = this.lookupReference('fringeRuleLinesForm');
			// load record in form
			this.currentForm.reset();
			this.currentForm.loadRecord(selectedRecord);
			// calling this mixin function to enable the toolbar
			// buttons like save/delete/duplicate
			this.enableButtonsOnRecordSelection(this.currentForm);
			
			//Load effective dated rows combo store
			var fringeRuleLineEfectiveDateComboStore = this.getStore('fringeLineEfectiveDateComboList');
			fringeRuleLineEfectiveDateComboStore.getProxy().setExtraParams({
				fringeLineId : selectedRecord.get('fringeLineId')
			});
			fringeRuleLineEfectiveDateComboStore.load(function(records,operation,success){
				if(success){
					if(records.length > 0){
						//load change of day rule detail
						me.fetchFringeRuleLineDetail(selectedRecord.get('fringeLineId'),me.lookupReference('effectiveDate').getRawValue());
					}
				}
			});
		}
	},
	
	fetchFringeRuleLineDetail : function(fringeLineId , effectiveDate) {
		var me = this;
		var paramsObject = '';
		if(effectiveDate ==  null){
			 paramsObject = {
					 'fringeLineId' : fringeLineId
					};
		} else {
			 paramsObject =	{
				 'fringeLineId' : fringeLineId,
				 'effectiveDate' : effectiveDate
				};
		}
		var fringeRuleLineDetailStore = Helper.getStoreObject('fringeRuleLinesController/getFringeRuleLineDetails','CapsPay.model.rules.FringeRuleLineDetail',paramsObject,false);
		fringeRuleLineDetailStore.load(function(records, operation,success) {
			if (success) {
				Ext.MessageBox.hide();
				if(operation._response.responseText != "" &&  operation._response.responseText != undefined) {
					//change of day detail data
					var fringeRuleLineDetailData = records;
					if(fringeRuleLineDetailData){
						var effectiveDate = new Date();
						//populate the change of day detail  
						for(var i = 0; i < fringeRuleLineDetailData.length; i++){
							var fringeRuleLineDetailModel = Ext.create('CapsPay.model.rules.FringeRuleLineDetail');
							Ext.apply(fringeRuleLineDetailModel.data,fringeRuleLineDetailData[i].data);
							if(fringeRuleLineDetailModel.get('effectiveDate')){
								effectiveDate = fringeRuleLineDetailModel.get('effectiveDate');//Ext.util.Format.date(new Date(fringeRuleLineDetailModel.get('effectiveDate')), Helper.getDefaultDateFormat());
								me.currentEffectiveDate = effectiveDate;
							}
							me.lookupReference('effectiveDate').setValue(new Date(effectiveDate));
							if(me.lookupReference('effectiveDateList').getStore().getCount() > 0){
								var effectiveDateListStore = me.lookupReference('effectiveDateList').getStore();
								var index = effectiveDateListStore.findExact('effectiveDate', effectiveDate);
								if (index > -1) {
									me.lookupReference('effectiveDateList').select(effectiveDateListStore.getAt(index));
								}
							}
							me.lookupReference('fringleLineEffectiveForm').loadRecord(fringeRuleLineDetailModel);
							me.lookupReference('fringeLineRuleDetailForm').loadRecord(fringeRuleLineDetailModel);
						}
					}
				}
			}
		});
	},
	
	//saving/updating the form
	onSaveBtnClick : function(btn) {
		var me = this;
		this.formFieldValues = this.prepareRequestObject();
		// checking effective date exists or not
		var effeticeDateListStore = this.lookupReference('effectiveDateList').getStore();
		if(me.currentForm.isValid() && me.isValidContent()) {
			if(this.formFieldValues.fringeLineId != '' && this.lookupReference('effectiveDate').getValue() != undefined && effeticeDateListStore.getCount() > 0){
				if(this.currentEffectiveDate != this.lookupReference('effectiveDate').getRawValue()){
					var recordIndex = effeticeDateListStore.findExact('effectiveDate', this.lookupReference('effectiveDate').getRawValue());
					if(recordIndex > -1){
						Helper.showMessage('Information','That effective date already exist - select it from the drop-down before making changes',null,Ext.MessageBox.INFO);
					} else { // create new effective date
						//this.formFieldValues = me.updateDetailId(this.formFieldValues, true);
						me.getConfirmation('Do you want to create a new effective-dated row?','Confirm' , me.formFieldValues.fringeLineId);
					}
				} else { // update record
					me.save(me);
				}
			}
			else{ //new record 
				me.getConfirmation('Do you want to create a new effective-dated row?','Confirm' , me.formFieldValues.fringeLineId);
			}
		}
	},
	
	//Common code to display the confirmation message before submision of form
	getConfirmation : function(confirmationMsg, title, fringeLineId) {
		var me = this;
		Ext.Msg.show({
			title : (title != "") ? title : 'Confirm',
			msg : confirmationMsg,
			buttons : Ext.Msg.YESNO,
			icon : Ext.Msg.QUESTION,
			fn : function(btn) {
				if (btn === 'yes') {
					//submiting the record
					if(fringeLineId != '' && fringeLineId != undefined) {
						me.formFieldValues = me.updateDetailId(me.formFieldValues, true);
					}
					me.save(me);
				} else {
					if(fringeLineId != '' && fringeLineId != undefined) {
						me.formFieldValues = me.updateDetailId(me.formFieldValues, false);
						me.save(me);
					} else {
						return;
					}
				}
			}

		});
	},
	
	updateDetailId : function(formValues , isNewRecordUnderSameFringeRuleLineId){
		if(isNewRecordUnderSameFringeRuleLineId){
			var fringeRuleLineDetailDto = formValues.fringeRuleLineDetailDto;
			for(var i = 0 ; i < fringeRuleLineDetailDto.length ; i++){
				fringeRuleLineDetailDto[i].fringeLineDetailId = null;
			} 
		}
		return formValues;
	},
	
	prepareRequestObject : function(){
		var me = this;	
		me.currentForm = me.lookupReference('fringeRuleLinesForm');
		me.currentGrid = me.lookupReference('fringeRuleLinesGrid');
		
		var fringeRuleId = me.lookupReference('gridFringeRuleCmb').getValue();
		var fringeRuleLine = me.lookupReference('fringleRuleLineInfoForm').getValues();
		if (me.lookupReference('fringeTypeCombo').getSelectedRecord())
		fringeRuleLine.fringeType = me.lookupReference('fringeTypeCombo').getSelectedRecord().get('fringeType');
		if (me.lookupReference('fringeTypeCombo').getSelectedRecord())
		fringeRuleLine.fringeSubType = me.lookupReference('fringeTypeCombo').getSelectedRecord().get('fringeSubType');
		fringeRuleLine.fringeRuleId = fringeRuleId;
		
		var fringeRuleLineDetails = me.lookupReference('fringeLineRuleDetailForm').getValues();
		var effectiveDate = me.lookupReference('effectiveDate').getRawValue();
		var expiryDate = this.lookupReference('expiryDate').getRawValue();
		fringeRuleLineDetails.effectiveDate = effectiveDate;
		fringeRuleLineDetails.expiryDate = expiryDate;
		fringeRuleLine.fringeRuleLineDetailDto = fringeRuleLineDetails;
		this.formFieldValues = fringeRuleLine;
		return me.formFieldValues;
	},
	
	/* function to provide the duplicate functionality */
	onDuplicateBtnClick : function(btn) {
		var me = this;
		// prepare request object
		this.formFieldValues = this.prepareRequestObject();
		this.formFieldValues.fringeLineId = null;
		var fringeRuleLineDetailDto = this.formFieldValues.fringeRuleLineDetailDto;
			for(var i = 0 ; i < fringeRuleLineDetailDto.length ; i++){
				fringeRuleLineDetailDto[i].fringeLineId = null;
				fringeRuleLineDetailDto[i].fringeLineDetailId = null;
			}
		// code to copy record
		this.showConfirmation('Confirm that you want to duplicate this row"?', 'Confirm',Helper.COPY_OPERATION,
				this.lookupReference('fringeRuleLinesGrid'),this.lookupReference('fringeRuleLinesForm').getForm(), me.formFieldValues);
	},
	
	//Common code to display the confirmation message before submision of form
	showConfirmation : function(confirmationMsg, title, operation, currentGrid,	currentForm, formFieldValues, isGridListRefresh) {
		var me = this;
		Ext.Msg.show({
			title : (title != "") ? title : 'Confirm',
			msg : (confirmationMsg != "") ? confirmationMsg	: 'Are you sure you want to delete this row?',
			buttons : Ext.Msg.YESNO,
			icon : Ext.Msg.QUESTION,
			fn : function(btn) {
				if (btn === 'yes') {
					//Showing the progress bar
					me.showProgressWindow('Updating, please wait...', 'Updating...');
					//submiting the record
					me.submitFormDetails(operation, currentGrid, currentForm, formFieldValues, isGridListRefresh);
					// clear the effective date combo
					me.lookupReference('effectiveDateList').getStore().removeAll();
				} else {
					return;
				}
			}

		});
	},
	
	save : function(controller){
		var me = controller;
		if (me.currentForm.isValid()) {
			// update the record
			if (me.formFieldValues.fringeLineId != null && me.formFieldValues.fringeLineId != '') { 
				me.saveFormDetails(me.currentGrid, me.currentForm, me.formFieldValues, true);
			} else { // new record saving
				me.saveFormDetails(me.currentGrid, me.currentForm, me.formFieldValues, false);
			}
			// clear the effective combo
			me.lookupReference('effectiveDateList').getStore().removeAll();
		}
	},
	
	onClearBtnClick : function(){
		this.formFieldValues = '';
		this.fringeLineId = null;
		this.currentEffectiveDate = null;
		//Searching the delete button
		var deleteBtn = Ext.ComponentQuery.query('button[text="Delete"]', this.lookupReference('fringeRuleLinesForm'))[0];
		//Searching the duplicate button
		var duplicateBtn = Ext.ComponentQuery.query('button[text="Duplicate"]', this.lookupReference('fringeRuleLinesForm'))[0];
		
		if (deleteBtn) {
			//enabling delete button
			deleteBtn.setDisabled(true);
		}
		if (duplicateBtn) {
			//enabling duplicate button
			duplicateBtn.setDisabled(true);
		}
		this.lookupReference('effectiveDateList').getStore().removeAll();
		this.lookupReference('fringeRuleLinesForm').reset();
	},
	
	onRefreshBtnClick : function(btn) {
		this.lookupReference('effectiveDateList').getStore().removeAll();
		this.reloadGrid(this.lookupReference('fringeRuleLinesGrid'), this.lookupReference('fringeRuleLinesForm'));
	},
	
	onFindVendorBtnClick : function(btn){
    	//open vendor name search window
		var me = this ;
		var vendorSearchWindow = Ext.create('CapsPay.view.adminview.rules.fringerulelines.FringeVendorSearchWindow');
    	var vendorSearchViewController = vendorSearchWindow.getController();
    	var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
		if(me.lookupReference('txtVendorNumber').getValue()){
			if(me.lookupReference('txtVendorNumber').getValue().trim() != '') {
				vendorSearchViewController.lookupReference('txtVendorNumber').setValue(me.lookupReference('txtVendorNumber').getValue());
				var vendorSearchStore = vendorSearchViewController.getStore('vendorSearchList');
				vendorSearchStore.getProxy().setExtraParams({
					'eorId' : eorCmb.getValue(),
					'vendorNumber' : me.lookupReference('txtVendorNumber').getValue().trim()
				});
				vendorSearchStore.load(function(records,operation,success){
					if(success){
						if(vendorSearchStore.getCount() == 0){
							Helper.showMessage('Error','No Vendors found for this criteria.',null,Ext.MessageBox.ERROR);
						}
					}
				});
			}
		}
    	// pass parent controller to pop up window
		vendorSearchViewController.parentViewController = me;
    } ,
    
    isValidContent : function() {
    	
		var payToEmployeeCheckBox = this.lookupReference('payToEmployeeCheckBox');
		var billToClientCheckBox = this.lookupReference('billToClientCheckBox');
		var payTypeCodeField = this.lookupReference('payTypeCodeField');
		var fringeTypeCombo = this.lookupReference('fringeTypeCombo');
		var includeHolidayCheckBox = this.lookupReference('includeHolidayCheckBox');
		var includeVacationCheckBox = this.lookupReference('includeVacationCheckBox');
		var includeGrossCheckBox = this.lookupReference('includeGrossCheckBox');
		var includeNpCheckBox = this.lookupReference('includeNpCheckBox');
		var fringeAmountField = this.lookupReference('fringeAmountField');
		var txtVendorNumber = this.lookupReference('txtVendorNumber');
				
		if((payToEmployeeCheckBox.getValue() != 1) && ((txtVendorNumber.getRawValue().length > 0) && (this.lookupReference('vendorId').getValue() < 1))) {
			Helper.showMessage('Error',"You must select a valid Vendor Number",null,Ext.MessageBox.ERROR);
			fringeAmountField.focus();
			return false;
		}
		
		if(fringeAmountField.getValue().length < 1) {
			Helper.showMessage('Error',"You must enter an amount for the fringe calculation",null,Ext.MessageBox.ERROR);
			fringeAmountField.focus();
			return false;
		}
		
		if((includeHolidayCheckBox.getValue() != 1) && (includeVacationCheckBox.getValue() != 1) && (includeGrossCheckBox.getValue() != 1)) {
			Helper.showMessage('Error',"You must include at least one type of payment",null,Ext.MessageBox.ERROR);
			includeHolidayCheckBox.focus();
			return false;
		}
		
		if((payToEmployeeCheckBox.getValue() == 1) && (!payTypeCodeField.getRawValue().trim().startsWith("FR-"))) {
			Helper.showMessage('Error',"Pay Type Code must start with 'FR-'",null,Ext.MessageBox.ERROR);
			payTypeCodeField.focus();
			return false;
		}
		
		if((payToEmployeeCheckBox.getValue() == 1) && (payTypeCodeField.getRawValue().trim().length < 1)) {
			Helper.showMessage('Error','You must enter a Pay Type Code for an Employee Fringe.',null,Ext.MessageBox.ERROR);
			payTypeCodeField.focus();
			return false;
		}
		
		if((payToEmployeeCheckBox.getValue() == 1) && (billToClientCheckBox.getValue() == 1)) {
			Helper.showMessage('Error',"You cannot check both 'pay to employee' and 'bill to client'",null,Ext.MessageBox.ERROR);
			fringeTypeCombo.focus();
			return false;
		}
    	
		return true;
    }
});
