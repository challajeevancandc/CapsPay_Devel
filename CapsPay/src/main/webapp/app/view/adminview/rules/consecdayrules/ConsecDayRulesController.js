/**
 * ConsecDayRules view controller
 * 
 * @author svangara
 */
Ext.define('CapsPay.view.adminview.rules.consecdayrules.ConsecDayRulesController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.rules-consecdayrules-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on
	 * respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	requires : ['CapsPay.model.rules.ConsecDayRuleDetail', 'CapsPay.model.rules.ConsecDayRules'],
	formFieldValues : '',
	consecutiveDayRuleId : null,
	currentEffectiveDate : null,
	
	enableAndDisablePayBandDependentField : function(payBandCombo, payCodeCombo, payRateSrcCombo, payHoursField ) {
		var me = this;
		if(me.lookupReference(payBandCombo).getRawValue().length > 0) {
			me.lookupReference(payCodeCombo).disable();
			me.lookupReference(payRateSrcCombo).disable();
			me.lookupReference(payHoursField).disable();
			me.lookupReference(payCodeCombo).clearValue();
			me.lookupReference(payRateSrcCombo).clearValue();
			//me.lookupReference(payHoursField).clearValue();
		} else {
			me.lookupReference(payCodeCombo).enable();
			me.lookupReference(payRateSrcCombo).enable();
			me.lookupReference(payHoursField).enable();
		}
	},

	onPayBand1Select : function(){
		var me = this;
		me.enableAndDisablePayBandDependentField('payBandCombo1', 'payCodeCombo1', 'payRateSrcCombo1', 'payHoursField1');
	},
	
	onPayBand2Select : function() {
		var me = this;
		me.enableAndDisablePayBandDependentField('payBandCombo2', 'payCodeCombo2', 'payRateSrcCombo2', 'payHoursField2');
	},
	onPayBand3Select : function() {
		var me = this;
		me.enableAndDisablePayBandDependentField('payBandCombo3', 'payCodeCombo3', 'payRateSrcCombo3', 'payHoursField3');
	},
	
	onPayBand4Select : function() {
		var me = this;
		me.enableAndDisablePayBandDependentField('payBandCombo4', 'payCodeCombo4', 'payRateSrcCombo4', 'payHoursField4');
	},
	
	onEffectiveDateSelect : function(combo, record, eOpts){
		Helper.showProgressWin('Loading...','Please wait...');
		this.lookupReference('effectiveDate').setValue(record.get('effectiveDate'));
		this.fetchConsecDayRuleDetail(this.consecutiveDayRuleId, record.get('effectiveDate').toString());
		this.currentEffectiveDate = record.get('effectiveDate');//Ext.util.Format.date(new Date(record.get('effectiveDate')), Helper.getDefaultDateFormat());
	},
	
	// On Grid Data selection populate detail form
	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		if (selectedRecord != undefined) {
			Helper.showProgressWin('Loading...','Please wait...');
			var me =  this;
			// store consecutiveDayRuleId
			this.consecutiveDayRuleId = selectedRecord.get('consecutiveDayRuleId');
			//Getting the current form object
			this.currentForm = this.lookupReference('consecDayRulesForm');
			// load record in form
			this.currentForm.reset();
			this.currentForm.loadRecord(selectedRecord);
			// calling this mixin function to enable the toolbar
			// buttons like save/delete/duplicate
			this.enableButtonsOnRecordSelection(this.currentForm);
			
			//Load effective dated rows combo store
			var consecDayRuleEffectiveDateComboStore = this.getStore('consecDayRuleEfectiveDateComboList');
			consecDayRuleEffectiveDateComboStore.getProxy().setExtraParams({
				consecutiveDayRuleId : selectedRecord.get('consecutiveDayRuleId')
			});
			consecDayRuleEffectiveDateComboStore.load(function(records,operation,success){
				if(success){
					if(records.length > 0){
						//load consecutive day rule detail
						me.fetchConsecDayRuleDetail(selectedRecord.get('consecutiveDayRuleId'), null);
					}
				}
			});
			
			
		}
	},
	
	fetchConsecDayRuleDetail : function(consecutiveDayRuleId , effectiveDate) {
		var me = this;
		var paramsObject = '';
		if(effectiveDate ==  null){
			 paramsObject = {
					 'consecutiveDayRuleId' : consecutiveDayRuleId
					};
		} else {
			 paramsObject =	{
				 'consecutiveDayRuleId' : consecutiveDayRuleId,
				 'effectiveDate' : effectiveDate
				};
		}
		var consecDayRuleHeaderDetailStore = Helper.getStoreObject('consecDayRulesController/getConsecDayRuleHeaderDetailsList','CapsPay.model.rules.ConsecDayRules',paramsObject,false);
		consecDayRuleHeaderDetailStore.load(function(records, operation,success) {
			if (success) {
				Ext.MessageBox.hide();
				if(operation._response.responseText != "" &&  operation._response.responseText != undefined) {
					var consecDayRuleDetailData = records;
					//populate the consec Day rule detail 
					if(consecDayRuleDetailData){
						var effectiveDate = new Date();
						for(var i = 0; i < consecDayRuleDetailData.length; i++){
							var consecDayRuleDetailModel = Ext.create('CapsPay.model.rules.ConsecDayRuleDetail');
							Ext.apply(consecDayRuleDetailModel.data,consecDayRuleDetailData[i].data);
							if(consecDayRuleDetailModel.get('effectiveDate')){
								effectiveDate = consecDayRuleDetailModel.get('effectiveDate');//Ext.util.Format.date(new Date(consecDayRuleDetailModel.get('effectiveDate')), Helper.getDefaultDateFormat());
								me.currentEffectiveDate = effectiveDate;
							}
							me.lookupReference('effectiveDate').setValue(effectiveDate);
							if(me.lookupReference('effectiveDateList').getStore().getCount() > 0){
								var effectiveDateListStore = me.lookupReference('effectiveDateList').getStore();
								var index = effectiveDateListStore.findExact('effectiveDate', effectiveDate);
								if (index > -1) {
									me.lookupReference('effectiveDateList').select(effectiveDateListStore.getAt(index));
								}
							}
							if(consecDayRuleDetailData[i].data.dayType == '1' ){
								me.lookupReference('dayType1Form').loadRecord(consecDayRuleDetailModel);
							}
							else if(consecDayRuleDetailData[i].data.dayType == '2' ){
								me.lookupReference('dayType2Form').loadRecord(consecDayRuleDetailModel);
							}
							else if(consecDayRuleDetailData[i].data.dayType == '3' ){
								me.lookupReference('dayType3Form').loadRecord(consecDayRuleDetailModel);
							}
							else if(consecDayRuleDetailData[i].data.dayType == '4' ){
								me.lookupReference('dayType4Form').loadRecord(consecDayRuleDetailModel);
							}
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
		if(me.lookupReference('consecDayRulesForm').isValid() && me.isValidContent()){
			if(this.formFieldValues.consecutiveDayRuleId != '' && this.lookupReference('effectiveDate').getValue() != undefined && effeticeDateListStore.getCount() > 0){
				if(this.currentEffectiveDate != this.lookupReference('effectiveDate').getRawValue()){
					var recordIndex = effeticeDateListStore.findExact('effectiveDate', this.lookupReference('effectiveDate').getRawValue());
					if(recordIndex > -1){
						Helper.showMessage('Information','That effective date already exist - select it from the drop-down before making changes',null,Ext.MessageBox.INFO);
					} else { // create new effective date
						//this.formFieldValues = me.updateDetailId(this.formFieldValues, true);
						me.getConfirmation('Do you want to create a new effective-dated row?','Confirm', me.formFieldValues.consecutiveDayRuleId);
					}
				} else { // update record
					me.save(me);
				}
			}
			else{ //new record 
				me.getConfirmation('Do you want to create a new effective-dated row?','Confirm', me.formFieldValues.consecutiveDayRuleId);
			}
		}
	},
	
	//Common code to display the confirmation message before submision of form
	getConfirmation : function(confirmationMsg, title, consecutiveDayRuleId) {
		var me = this;
		Ext.Msg.show({
			title : (title != "") ? title : 'Confirm?',
			msg : confirmationMsg,
			buttons : Ext.Msg.YESNO,
			icon : Ext.Msg.QUESTION,
			fn : function(btn) {
				if (btn === 'yes') {
					//submiting the record
					if(consecutiveDayRuleId != '' && consecutiveDayRuleId != undefined) {
						me.formFieldValues = me.updateDetailId(me.formFieldValues, true);
					}
					me.save(me);
				} else {
					if(consecutiveDayRuleId != '' && consecutiveDayRuleId != undefined){
						me.formFieldValues = me.updateDetailId(me.formFieldValues, false);
						me.save(me);
					} else {
						return;
					}
				}
			}

		});
	},
	updateDetailId : function(formValues , isNewRecordUnderSameConsecutiveDayRuleId){
		if(isNewRecordUnderSameConsecutiveDayRuleId){
			var consecutiveDayRuleDetailList = formValues.consecutiveDayRuleDetailList;
			for(var i = 0 ; i < consecutiveDayRuleDetailList.length ; i++){
				consecutiveDayRuleDetailList[i].consecutiveDayRuleDetailId = null;
			} 
		}
		return formValues;
	},
	
	prepareRequestObject : function(){
		var me = this;
		this.currentForm = this.lookupReference('consecDayRulesForm');
		this.currentGrid = this.lookupReference('consecDayRulesGrid');
		var consecDayRuleDetail = this.lookupReference('consecDayRuleForm').getValues();
		//get Daytype 1 detail
		var dayType1_ConsecDayRuleDetail = this.lookupReference('dayType1Form').getValues();
		dayType1_ConsecDayRuleDetail.effectiveDate = this.lookupReference('effectiveDate').getRawValue();
		//get Daytype 2 detail
		var dayType2_ConsecDayRuleDetail = this.lookupReference('dayType2Form').getValues();
		dayType2_ConsecDayRuleDetail.effectiveDate = this.lookupReference('effectiveDate').getRawValue();
		//get Daytype 3 detail
		var dayType3_ConsecDayRuleDetail = this.lookupReference('dayType3Form').getValues();
		dayType3_ConsecDayRuleDetail.effectiveDate = this.lookupReference('effectiveDate').getRawValue();
		//get Daytype 4 detail
		var dayType4_ConsecDayRuleDetail = this.lookupReference('dayType4Form').getValues();
		dayType4_ConsecDayRuleDetail.effectiveDate = this.lookupReference('effectiveDate').getRawValue();
		// creating consecutive Day Rule Detail List
		var consecutiveDayRuleDetailList = [];
		consecutiveDayRuleDetailList.push(dayType1_ConsecDayRuleDetail);
		consecutiveDayRuleDetailList.push(dayType2_ConsecDayRuleDetail);
		consecutiveDayRuleDetailList.push(dayType3_ConsecDayRuleDetail);
		consecutiveDayRuleDetailList.push(dayType4_ConsecDayRuleDetail);
		consecDayRuleDetail.consecutiveDayRuleDetailList = consecutiveDayRuleDetailList;
		this.formFieldValues = consecDayRuleDetail;
		return this.formFieldValues;
	},
	
	/* function to provide the duplicate functionality */
	onDuplicateBtnClick : function(btn) {
		var me = this;
		// prepare request object
		this.formFieldValues = this.prepareRequestObject();
		//get the form values
		var copyRuleName = this.lookupReference('ruleNameField').getValue()+ " - Copy";
		this.formFieldValues.consecutiveDayRuleName = copyRuleName;
		this.formFieldValues.consecutiveDayRuleId = null;
		var consecutiveDayRuleDetailList = this.formFieldValues.consecutiveDayRuleDetailList;
		//if(me.consecutiveDayRuleDetailId != null){
			for(var i = 0 ; i < consecutiveDayRuleDetailList.length ; i++){
				consecutiveDayRuleDetailList[i].consecutiveDayRuleId = null;
				consecutiveDayRuleDetailList[i].consecutiveDayRuleDetailId = null;
			} 
		//}
		// code to copy record
		this.showConfirmation('Confirm that you want to copy this row to "'+ copyRuleName + '"?', 'Confirm?',Helper.COPY_OPERATION,
				this.lookupReference('consecDayRulesGrid'),this.lookupReference('consecDayRulesForm').getForm(), me.formFieldValues);
	},
	
	//Common code to display the confirmation message before submision of form
	showConfirmation : function(confirmationMsg, title, operation, currentGrid,	currentForm, formFieldValues, isGridListRefresh) {
		var me = this;
		Ext.Msg.show({
			title : (title != "") ? title : 'Confirm?',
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
		if(me.currentForm.isValid() && me.isValidContent()){
			// update the record
			if (me.formFieldValues.consecutiveDayRuleId != null && me.formFieldValues.consecutiveDayRuleId != '') { 
				me.saveFormDetails(me.currentGrid, me.currentForm, me.formFieldValues, true);
			} else { // new record saving
				me.saveFormDetails(me.currentGrid, me.currentForm, me.formFieldValues, false);
			}
			
			me.enableAndDisablePayBandDependentField('payBandCombo1', 'payCodeCombo1', 'payRateSrcCombo1', 'payHoursField1');
			me.enableAndDisablePayBandDependentField('payBandCombo2', 'payCodeCombo2', 'payRateSrcCombo2', 'payHoursField2');
			me.enableAndDisablePayBandDependentField('payBandCombo3', 'payCodeCombo3', 'payRateSrcCombo3', 'payHoursField3');
			me.enableAndDisablePayBandDependentField('payBandCombo4', 'payCodeCombo4', 'payRateSrcCombo4', 'payHoursField4');
			// clear the effective date combo
			me.lookupReference('effectiveDateList').getStore().removeAll();
		}
	},
	
	onClearBtnClick : function(){
		var me = this;
		this.formFieldValues = '';
		this.consecutiveDayRuleId = null;
		this.currentEffectiveDate = null;
		//Searching the delete button
		var deleteBtn = Ext.ComponentQuery.query('button[text="Delete"]', this.lookupReference('consecDayRulesForm'))[0];
		//Searching the duplicate button
		var duplicateBtn = Ext.ComponentQuery.query('button[text="Duplicate"]', this.lookupReference('consecDayRulesForm'))[0];
		
		if (deleteBtn) {
			//enabling delete button
			deleteBtn.setDisabled(true);
		}
		if (duplicateBtn) {
			//enabling duplicate button
			duplicateBtn.setDisabled(true);
		}
		this.lookupReference('effectiveDateList').getStore().removeAll();
		this.lookupReference('consecDayRulesForm').reset();
		
		me.enableAndDisablePayBandDependentField('payBandCombo1', 'payCodeCombo1', 'payRateSrcCombo1', 'payHoursField1');
		me.enableAndDisablePayBandDependentField('payBandCombo2', 'payCodeCombo2', 'payRateSrcCombo2', 'payHoursField2');
		me.enableAndDisablePayBandDependentField('payBandCombo3', 'payCodeCombo3', 'payRateSrcCombo3', 'payHoursField3');
		me.enableAndDisablePayBandDependentField('payBandCombo4', 'payCodeCombo4', 'payRateSrcCombo4', 'payHoursField4');
		
	},
	
	// Refreshing the grid data
	onRefreshBtnClick : function(btn) {
		this.reloadGrid(this.lookupReference(this.getView().gridReference),	this.lookupReference(this.getView().formReference));
		var me = this;
		// clear the effective date combo
		me.lookupReference('effectiveDateList').getStore().removeAll();
		me.enableAndDisablePayBandDependentField('payBandCombo1', 'payCodeCombo1', 'payRateSrcCombo1', 'payHoursField1');
		me.enableAndDisablePayBandDependentField('payBandCombo2', 'payCodeCombo2', 'payRateSrcCombo2', 'payHoursField2');
		me.enableAndDisablePayBandDependentField('payBandCombo3', 'payCodeCombo3', 'payRateSrcCombo3', 'payHoursField3');
		me.enableAndDisablePayBandDependentField('payBandCombo4', 'payCodeCombo4', 'payRateSrcCombo4', 'payHoursField4');
	},
	
			
	isValidContent : function(){
		if(!this.lookupReference('cbIsWork').getValue()){
			if ((this.lookupReference('payCodeCombo1').getRawValue().length < 1) && (!this.lookupReference('payCodeCombo1').isDisabled())) {
				Helper.showMessage('Error','You must select Pay Codes on all lines before saving',null,Ext.MessageBox.ERROR);
				this.lookupReference('payCodeCombo1').focus();
				return false;
			}
			
			if ((this.lookupReference('payCodeCombo2').getRawValue().length < 1) && (!this.lookupReference('payCodeCombo2').isDisabled())) {
				Helper.showMessage('Error','You must select Pay Codes on all lines before saving',null,Ext.MessageBox.ERROR);
				this.lookupReference('payCodeCombo2').focus();
				return false;
			}
			
			if ((this.lookupReference('payCodeCombo3').getRawValue().length < 1) && (!this.lookupReference('payCodeCombo3').isDisabled())) {
				Helper.showMessage('Error','You must select Pay Codes on all lines before saving',null,Ext.MessageBox.ERROR);
				this.lookupReference('payCodeCombo3').focus();
				return false;
			}
			
			if ((this.lookupReference('payCodeCombo4').getRawValue().length < 1) && (!this.lookupReference('payCodeCombo4').isDisabled())) {
				Helper.showMessage('Error','You must select Pay Codes on all lines before saving',null,Ext.MessageBox.ERROR);
				this.lookupReference('payCodeCombo4').focus();
				return false;
			}
			
			if ((this.lookupReference('pensionCodeCombo1').getRawValue().length < 1) && (!this.lookupReference('pensionCodeCombo1').isDisabled())) {
				Helper.showMessage('Error','You must select Pension Codes on all lines before saving',null,Ext.MessageBox.ERROR);
				this.lookupReference('pensionCodeCombo1').focus();
				return false;
			}
			
			if ((this.lookupReference('pensionCodeCombo2').getRawValue().length < 1) && (!this.lookupReference('pensionCodeCombo2').isDisabled())) {
				Helper.showMessage('Error','You must select Pension Codes on all lines before saving',null,Ext.MessageBox.ERROR);
				this.lookupReference('pensionCodeCombo2').focus();
				return false;
			}
			
			if ((this.lookupReference('pensionCodeCombo3').getRawValue().length < 1) && (!this.lookupReference('pensionCodeCombo3').isDisabled())) {
				Helper.showMessage('Error','You must select Pension Codes on all lines before saving',null,Ext.MessageBox.ERROR);
				this.lookupReference('pensionCodeCombo3').focus();
				return false;
			}
			
			if ((this.lookupReference('pensionCodeCombo4').getRawValue().length < 1) && (!this.lookupReference('pensionCodeCombo4').isDisabled())) {
				Helper.showMessage('Error','You must select Pension Codes on all lines before saving',null,Ext.MessageBox.ERROR);
				this.lookupReference('pensionCodeCombo4').focus();
				return false;
			}
		}
		return true;
	},
	
	isWorkChecked : function(checkbox, newValue, oldValue, eOpts) {
		if (newValue) {
			this.lookupReference('cbCountsToConsec1').setValue(true);
			this.lookupReference('cbCountsToConsec2').setValue(false);
			this.lookupReference('cbCountsToConsec3').setValue(false);
			this.lookupReference('cbCountsToConsec4').setValue(false);
			
			this.lookupReference('cbCountsToWorkweek1').setValue(true);
			this.lookupReference('cbCountsToWorkweek2').setValue(false);
			this.lookupReference('cbCountsToWorkweek3').setValue(false);
			this.lookupReference('cbCountsToWorkweek4').setValue(false);
			
			this.lookupReference('cbCountsTo2ConsecIdle1').setValue(false);
			this.lookupReference('cbCountsTo2ConsecIdle2').setValue(false);
			this.lookupReference('cbCountsTo2ConsecIdle3').setValue(false);
			this.lookupReference('cbCountsTo2ConsecIdle4').setValue(false);
			
			this.lookupReference('cbIncludeInWklyOtTotal1').setValue(true);
			this.lookupReference('cbIncludeInWklyOtTotal2').setValue(false);
			this.lookupReference('cbIncludeInWklyOtTotal3').setValue(false);
			this.lookupReference('cbIncludeInWklyOtTotal4').setValue(false);
			
			this.lookupReference('cbincludeDayInWklyGuar1').setValue(true);
			this.lookupReference('cbincludeDayInWklyGuar2').setValue(false);
			this.lookupReference('cbincludeDayInWklyGuar3').setValue(false);
			this.lookupReference('cbincludeDayInWklyGuar4').setValue(false);
			
			this.lookupReference('payBandCombo1').setValue("");
			this.lookupReference('payBandCombo2').setValue("");
			this.lookupReference('payBandCombo3').setValue("");
			this.lookupReference('payBandCombo4').setValue("");
			
			this.lookupReference('payCodeCombo1').setValue("");
			this.lookupReference('payCodeCombo2').setValue("");
			this.lookupReference('payCodeCombo3').setValue("");
			this.lookupReference('payCodeCombo4').setValue("");
			
			this.lookupReference('payRateSrcCombo1').setValue("");
			this.lookupReference('payRateSrcCombo2').setValue("");
			this.lookupReference('payRateSrcCombo3').setValue("");
			this.lookupReference('payRateSrcCombo4').setValue("");
			
			this.lookupReference('payHoursField1').setValue("");
			this.lookupReference('payHoursField2').setValue("");
			this.lookupReference('payHoursField3').setValue("");
			this.lookupReference('payHoursField4').setValue("");
			
			this.lookupReference('otPremiumField1').setValue("");
			this.lookupReference('otPremiumField2').setValue("");
			this.lookupReference('otPremiumField3').setValue("");
			this.lookupReference('otPremiumField4').setValue("");
		} 
		else {
			this.lookupReference('cbCountsToConsec1').setValue(false);
			this.lookupReference('cbCountsToWorkweek1').setValue(false);
			this.lookupReference('cbIncludeInWklyOtTotal1').setValue(false);
			this.lookupReference('cbincludeDayInWklyGuar1').setValue(false);
		}

	}
});
