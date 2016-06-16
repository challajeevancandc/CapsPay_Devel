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
		var me = this;
		Helper.showProgressWin('Loading...','Please wait...');
		me.lookupReference('effectiveDate').setValue(record.get('effectiveDate'));
		me.fetchConsecDayRuleDetail(me.consecutiveDayRuleId, record.get('effectiveDate').toString());
		me.currentEffectiveDate = record.get('effectiveDate');//Ext.util.Format.date(new Date(record.get('effectiveDate')), Helper.getDefaultDateFormat());
	},
	
	// On Grid Data selection populate detail form
	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		var me = this;
		if (selectedRecord != undefined) {
			Helper.showProgressWin('Loading...','Please wait...');
			// store consecutiveDayRuleId
			me.consecutiveDayRuleId = selectedRecord.get('consecutiveDayRuleId');
			//Getting the current form object
			me.currentForm = me.lookupReference('consecDayRulesForm');
			// load record in form
			me.currentForm.reset();
			me.currentForm.loadRecord(selectedRecord);
			// calling this mixin function to enable the toolbar
			// buttons like save/delete/duplicate
			me.enableButtonsOnRecordSelection(me.currentForm);
			
			//Load effective dated rows combo store
			var consecDayRuleEffectiveDateComboStore = me.getStore('consecDayRuleEfectiveDateComboList');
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
		me.formFieldValues = me.prepareRequestObject();
		// checking effective date exists or not
		var effeticeDateListStore = me.lookupReference('effectiveDateList').getStore();
		if(me.lookupReference('consecDayRulesForm').isValid() && me.isValidContent()){
			if(me.formFieldValues.consecutiveDayRuleId != '' && me.lookupReference('effectiveDate').getValue() != undefined && effeticeDateListStore.getCount() > 0){
				if(me.currentEffectiveDate != me.lookupReference('effectiveDate').getRawValue()){
					var recordIndex = effeticeDateListStore.findExact('effectiveDate', me.lookupReference('effectiveDate').getRawValue());
					if(recordIndex > -1){
						Helper.showMessage('Information','That effective date already exist - select it from the drop-down before making changes',null,Ext.MessageBox.INFO);
					} else { // create new effective date
						//me.formFieldValues = me.updateDetailId(me.formFieldValues, true);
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
		me.currentForm = me.lookupReference('consecDayRulesForm');
		me.currentGrid = me.lookupReference('consecDayRulesGrid');
		var consecDayRuleDetail = me.lookupReference('consecDayRuleForm').getValues();
		//get Daytype 1 detail
		var dayType1_ConsecDayRuleDetail = me.lookupReference('dayType1Form').getValues();
		dayType1_ConsecDayRuleDetail.effectiveDate = me.lookupReference('effectiveDate').getRawValue();
		//get Daytype 2 detail
		var dayType2_ConsecDayRuleDetail = me.lookupReference('dayType2Form').getValues();
		dayType2_ConsecDayRuleDetail.effectiveDate = me.lookupReference('effectiveDate').getRawValue();
		//get Daytype 3 detail
		var dayType3_ConsecDayRuleDetail = me.lookupReference('dayType3Form').getValues();
		dayType3_ConsecDayRuleDetail.effectiveDate = me.lookupReference('effectiveDate').getRawValue();
		//get Daytype 4 detail
		var dayType4_ConsecDayRuleDetail = me.lookupReference('dayType4Form').getValues();
		dayType4_ConsecDayRuleDetail.effectiveDate = me.lookupReference('effectiveDate').getRawValue();
		// creating consecutive Day Rule Detail List
		var consecutiveDayRuleDetailList = [];
		consecutiveDayRuleDetailList.push(dayType1_ConsecDayRuleDetail);
		consecutiveDayRuleDetailList.push(dayType2_ConsecDayRuleDetail);
		consecutiveDayRuleDetailList.push(dayType3_ConsecDayRuleDetail);
		consecutiveDayRuleDetailList.push(dayType4_ConsecDayRuleDetail);
		consecDayRuleDetail.consecutiveDayRuleDetailList = consecutiveDayRuleDetailList;
		me.formFieldValues = consecDayRuleDetail;
		return me.formFieldValues;
	},
	
	/* function to provide the duplicate functionality */
	onDuplicateBtnClick : function(btn) {
		var me = this;
		// prepare request object
		me.formFieldValues = me.prepareRequestObject();
		//get the form values
		var copyRuleName = me.lookupReference('ruleNameField').getValue()+ " - Copy";
		me.formFieldValues.consecutiveDayRuleName = copyRuleName;
		me.formFieldValues.consecutiveDayRuleId = null;
		var consecutiveDayRuleDetailList = me.formFieldValues.consecutiveDayRuleDetailList;
		//if(me.consecutiveDayRuleDetailId != null){
			for(var i = 0 ; i < consecutiveDayRuleDetailList.length ; i++){
				consecutiveDayRuleDetailList[i].consecutiveDayRuleId = null;
				consecutiveDayRuleDetailList[i].consecutiveDayRuleDetailId = null;
			} 
		//}
		// code to copy record
			if(me.lookupReference('consecDayRulesForm').isValid() && me.isValidContent()){
				me.showConfirmation('Confirm that you want to copy this row to "'+ copyRuleName + '"?', 'Confirm',Helper.COPY_OPERATION,
						me.lookupReference('consecDayRulesGrid'),me.lookupReference('consecDayRulesForm').getForm(), me.formFieldValues);
			}
		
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
		me.formFieldValues = '';
		me.consecutiveDayRuleId = null;
		me.currentEffectiveDate = null;
		//Searching the delete button
		var deleteBtn = Ext.ComponentQuery.query('button[text="Delete"]', me.lookupReference('consecDayRulesForm'))[0];
		//Searching the duplicate button
		var duplicateBtn = Ext.ComponentQuery.query('button[text="Duplicate"]', me.lookupReference('consecDayRulesForm'))[0];
		
		if (deleteBtn) {
			//enabling delete button
			deleteBtn.setDisabled(true);
		}
		if (duplicateBtn) {
			//enabling duplicate button
			duplicateBtn.setDisabled(true);
		}
		me.lookupReference('effectiveDateList').getStore().removeAll();
		me.lookupReference('consecDayRulesForm').reset();
		
		me.enableAndDisablePayBandDependentField('payBandCombo1', 'payCodeCombo1', 'payRateSrcCombo1', 'payHoursField1');
		me.enableAndDisablePayBandDependentField('payBandCombo2', 'payCodeCombo2', 'payRateSrcCombo2', 'payHoursField2');
		me.enableAndDisablePayBandDependentField('payBandCombo3', 'payCodeCombo3', 'payRateSrcCombo3', 'payHoursField3');
		me.enableAndDisablePayBandDependentField('payBandCombo4', 'payCodeCombo4', 'payRateSrcCombo4', 'payHoursField4');
		
	},
	
	// Refreshing the grid data
	onRefreshBtnClick : function(btn) {
		var me = this;
		me.reloadGrid(me.lookupReference(me.getView().gridReference), me.lookupReference(me.getView().formReference));
		// clear the effective date combo
		me.lookupReference('effectiveDateList').getStore().removeAll();
		me.enableAndDisablePayBandDependentField('payBandCombo1', 'payCodeCombo1', 'payRateSrcCombo1', 'payHoursField1');
		me.enableAndDisablePayBandDependentField('payBandCombo2', 'payCodeCombo2', 'payRateSrcCombo2', 'payHoursField2');
		me.enableAndDisablePayBandDependentField('payBandCombo3', 'payCodeCombo3', 'payRateSrcCombo3', 'payHoursField3');
		me.enableAndDisablePayBandDependentField('payBandCombo4', 'payCodeCombo4', 'payRateSrcCombo4', 'payHoursField4');
	},
	
			
	isValidContent : function(){
		var me = this;
		if(!me.lookupReference('cbIsWork').getValue()){
			if ((me.lookupReference('payCodeCombo1').getRawValue().length < 1) && (!me.lookupReference('payCodeCombo1').isDisabled())) {
				Helper.showMessage('Error','You must select Pay Codes on all lines before saving',null,Ext.MessageBox.ERROR);
				me.lookupReference('payCodeCombo1').focus();
				return false;
			}
			
			if ((me.lookupReference('payCodeCombo2').getRawValue().length < 1) && (!me.lookupReference('payCodeCombo2').isDisabled())) {
				Helper.showMessage('Error','You must select Pay Codes on all lines before saving',null,Ext.MessageBox.ERROR);
				me.lookupReference('payCodeCombo2').focus();
				return false;
			}
			
			if ((me.lookupReference('payCodeCombo3').getRawValue().length < 1) && (!me.lookupReference('payCodeCombo3').isDisabled())) {
				Helper.showMessage('Error','You must select Pay Codes on all lines before saving',null,Ext.MessageBox.ERROR);
				me.lookupReference('payCodeCombo3').focus();
				return false;
			}
			
			if ((me.lookupReference('payCodeCombo4').getRawValue().length < 1) && (!me.lookupReference('payCodeCombo4').isDisabled())) {
				Helper.showMessage('Error','You must select Pay Codes on all lines before saving',null,Ext.MessageBox.ERROR);
				me.lookupReference('payCodeCombo4').focus();
				return false;
			}
			
			if ((me.lookupReference('pensionCodeCombo1').getRawValue().length < 1) && (!me.lookupReference('pensionCodeCombo1').isDisabled())) {
				Helper.showMessage('Error','You must select Pension Codes on all lines before saving',null,Ext.MessageBox.ERROR);
				me.lookupReference('pensionCodeCombo1').focus();
				return false;
			}
			
			if ((me.lookupReference('pensionCodeCombo2').getRawValue().length < 1) && (!me.lookupReference('pensionCodeCombo2').isDisabled())) {
				Helper.showMessage('Error','You must select Pension Codes on all lines before saving',null,Ext.MessageBox.ERROR);
				me.lookupReference('pensionCodeCombo2').focus();
				return false;
			}
			
			if ((me.lookupReference('pensionCodeCombo3').getRawValue().length < 1) && (!me.lookupReference('pensionCodeCombo3').isDisabled())) {
				Helper.showMessage('Error','You must select Pension Codes on all lines before saving',null,Ext.MessageBox.ERROR);
				me.lookupReference('pensionCodeCombo3').focus();
				return false;
			}
			
			if ((me.lookupReference('pensionCodeCombo4').getRawValue().length < 1) && (!me.lookupReference('pensionCodeCombo4').isDisabled())) {
				Helper.showMessage('Error','You must select Pension Codes on all lines before saving',null,Ext.MessageBox.ERROR);
				me.lookupReference('pensionCodeCombo4').focus();
				return false;
			}
		}
		return true;
	},
	
	isWorkChecked : function(checkbox, newValue, oldValue, eOpts) {
		var me = this;
		if (newValue) {
			me.lookupReference('cbCountsToConsec1').setValue(true);
			me.lookupReference('cbCountsToConsec2').setValue(false);
			me.lookupReference('cbCountsToConsec3').setValue(false);
			me.lookupReference('cbCountsToConsec4').setValue(false);
			
			me.lookupReference('cbCountsToWorkweek1').setValue(true);
			me.lookupReference('cbCountsToWorkweek2').setValue(false);
			me.lookupReference('cbCountsToWorkweek3').setValue(false);
			me.lookupReference('cbCountsToWorkweek4').setValue(false);
			
			me.lookupReference('cbCountsTo2ConsecIdle1').setValue(false);
			me.lookupReference('cbCountsTo2ConsecIdle2').setValue(false);
			me.lookupReference('cbCountsTo2ConsecIdle3').setValue(false);
			me.lookupReference('cbCountsTo2ConsecIdle4').setValue(false);
			
			me.lookupReference('cbIncludeInWklyOtTotal1').setValue(true);
			me.lookupReference('cbIncludeInWklyOtTotal2').setValue(false);
			me.lookupReference('cbIncludeInWklyOtTotal3').setValue(false);
			me.lookupReference('cbIncludeInWklyOtTotal4').setValue(false);
			
			me.lookupReference('cbincludeDayInWklyGuar1').setValue(true);
			me.lookupReference('cbincludeDayInWklyGuar2').setValue(false);
			me.lookupReference('cbincludeDayInWklyGuar3').setValue(false);
			me.lookupReference('cbincludeDayInWklyGuar4').setValue(false);
			
			me.lookupReference('payBandCombo1').setValue("");
			me.lookupReference('payBandCombo2').setValue("");
			me.lookupReference('payBandCombo3').setValue("");
			me.lookupReference('payBandCombo4').setValue("");
			
			me.lookupReference('payCodeCombo1').setValue("");
			me.lookupReference('payCodeCombo2').setValue("");
			me.lookupReference('payCodeCombo3').setValue("");
			me.lookupReference('payCodeCombo4').setValue("");
			
			me.lookupReference('payRateSrcCombo1').setValue("");
			me.lookupReference('payRateSrcCombo2').setValue("");
			me.lookupReference('payRateSrcCombo3').setValue("");
			me.lookupReference('payRateSrcCombo4').setValue("");
			
			me.lookupReference('payHoursField1').setValue("");
			me.lookupReference('payHoursField2').setValue("");
			me.lookupReference('payHoursField3').setValue("");
			me.lookupReference('payHoursField4').setValue("");
			
			me.lookupReference('otPremiumField1').setValue("");
			me.lookupReference('otPremiumField2').setValue("");
			me.lookupReference('otPremiumField3').setValue("");
			me.lookupReference('otPremiumField4').setValue("");
		} 
		else {
			me.lookupReference('cbCountsToConsec1').setValue(false);
			me.lookupReference('cbCountsToWorkweek1').setValue(false);
			me.lookupReference('cbIncludeInWklyOtTotal1').setValue(false);
			me.lookupReference('cbincludeDayInWklyGuar1').setValue(false);
		}

	}
});
