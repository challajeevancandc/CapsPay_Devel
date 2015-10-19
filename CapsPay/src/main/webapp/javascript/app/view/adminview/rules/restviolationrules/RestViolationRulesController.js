/**
 * Admin's rules - Rest Violation Rules view controller
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.rules.restviolationrules.RestViolationRulesController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.rules-restviolationrules-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on
	 * respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],

	requires : ['CapsPay.model.rules.RestViolationRuleDetail'],
	formFieldValues : '',
	restViolationRuleId : null,
	currentEffectiveDate : null,
	
	onEffectiveDateSelect : function(combo, record, eOpts){
		Helper.showProgressWin('Loading...','Please wait...');
		this.lookupReference('effectiveDate').setValue(new Date(record.get('effectiveDate')));
		debugger;
		this.fetchRestViolationRuleDetail(this.restViolationRuleId, record.get('effectiveDate').toString());
		this.currentEffectiveDate = Ext.util.Format.date(new Date(record.get('effectiveDate')), Helper.getDefaultDateFormat());
	},
	
	// On Grid Data selection populate detail form
	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		if (selectedRecord != undefined) {
			Helper.showProgressWin('Loading...','Please wait...');
			var me =  this;
			// store restViolationRuleId
			this.restViolationRuleId = selectedRecord.get('restViolationRuleId');
			//Getting the current form object
			this.currentForm = this.lookupReference('restViolationRulesForm');
			// load record in form
			this.currentForm.loadRecord(selectedRecord);
			// calling this mixin function to enable the toolbar
			// buttons like save/delete/duplicate
			this.enableButtonsOnRecordSelection(this.currentForm);
			
			//Load effective dated rows combo store
			var restViolationRuleEffectiveDateComboStore = this.getStore('restViolationRuleEffectiveDateComboList');
			restViolationRuleEffectiveDateComboStore.getProxy().setExtraParams({
				restViolationRuleId : selectedRecord.get('restViolationRuleId')
			});
			restViolationRuleEffectiveDateComboStore.load(function(records,operation,success){
				if(success){
					if(records.length > 0){
						me.lookupReference('effectiveDateList').setValue(restViolationRuleEffectiveDateComboStore.first().data.effectiveDate);
						me.lookupReference('effectiveDate').setValue(new Date(restViolationRuleEffectiveDateComboStore.first().data.effectiveDate));
					}
					
				}
			});
			
			//load ot rule header detail
			debugger;
			me.fetchRestViolationRuleDetail(selectedRecord.get('restViolationRuleId'),null);
		}
	},
	
	fetchRestViolationRuleDetail : function(restViolationRuleId , effectiveDate) {
		var me = this;
		var paramsObject = '';
		if(effectiveDate ==  null){
			 paramsObject = {
					 'restViolationRuleId' : restViolationRuleId
					};
		} else {
			 paramsObject =	{
				 'restViolationRuleId' : restViolationRuleId,
				 'effectiveDate' : effectiveDate
				};
		}
		var restViolationRuleDetailStore = Helper.getStoreObject('restViolationRuleController/getRestViolationRuleDetails','CapsPay.model.rules.RestViolationRules',paramsObject,false);
		restViolationRuleDetailStore.load(function(records, operation,success) {
			if (success) {
				Ext.MessageBox.hide();
				if(records.length > 0){
					//ot rule header data
					var restViolationDetailData = records[0];
					var effectiveDate = new Date();
					if(restViolationDetailData.get('effectiveDate')){
						effectiveDate = Ext.util.Format.date(new Date(restViolationDetailData.get('effectiveDate')), Helper.getDefaultDateFormat());
						me.currentEffectiveDate = effectiveDate;
					}
					me.lookupReference('restViolationRuleDetailForm').loadRecord(restViolationDetailData);
					me.lookupReference('effectiveDate').setValue(new Date(effectiveDate));
					
					//ot rule header detail data
					var restViolationRuleDetailData = records[0].get('restViolationRuleDetailDtoList');
//					populate the header detail 
					for(var i = 0; i < restViolationRuleDetailData.length; i++){
						var restViolationRuleDetailModel = Ext.create('CapsPay.model.rules.RestViolationRuleDetail');
						Ext.apply(restViolationRuleDetailModel.data,restViolationRuleDetailData[i]);
						me.lookupReference('restViolationRuleDetailForm').loadRecord(restViolationRuleDetailModel);
//						if(restViolationRuleDetailData[i].dayCode == '5' ){
//							me.lookupReference('dayCode5Form').loadRecord(restViolationRuleDetailModel);
//						}
//						else if(restViolationRuleDetailData[i].dayCode == '6' ){
//							me.lookupReference('dayCode6Form').loadRecord(restViolationRuleDetailModel);
//						}
//						else if(restViolationRuleDetailData[i].dayCode == '7' ){
//							me.lookupReference('dayCode7Form').loadRecord(restViolationRuleDetailModel);
//						}
//						else if(restViolationRuleDetailData[i].dayCode == 'H' ){
//							me.lookupReference('dayCodeHForm').loadRecord(restViolationRuleDetailModel);
//						}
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
		if(this.formFieldValues.restViolationRuleId != '' && this.lookupReference('effectiveDate').getValue() != undefined && effeticeDateListStore.getCount() > 0){
			if(this.currentEffectiveDate != this.lookupReference('effectiveDate').getRawValue()){
				var recordIndex = effeticeDateListStore.findExact('effectiveDate', this.lookupReference('effectiveDate').getRawValue());
				if(recordIndex > -1){
					Helper.showMessage('Information','That effective date already exist - select it from the drop-down before making changes',null,Ext.MessageBox.INFO)
				} else { // create new effective date
					Helper.showConfirmation('Do you want to create a new effective-dated row?','Confirm',me.save(me));
				}
			} else { // update record
				me.save(me);
			}
		}
		else{ //new record 
			me.save(me);
		}
		
		//me.save();
			
	},
	
	prepareRequestObject : function(){
		debugger;
		var me = this;	
		this.currentForm = this.lookupReference('restViolationRulesForm');
		this.currentGrid = this.lookupReference('restViolationRulesGrid');
		var restViolationRuleForm = this.lookupReference('restViolationRuleForm').getValues();
		restViolationRuleForm.isActive = this.lookupReference('isActive').getValue() ? 1 : 0;
//		restViolationRuleForm.isStandardRule = this.lookupReference('isStandardRule').getValue() ? 1 : 0;
		var restViolationRuleDetail = this.lookupReference('restViolationRuleDetailForm').getValues();
//		if(this.lookupReference('longDayRuleCombo').getValue() != null){
//			restViolationRuleDetail.otRuleLongDayId = this.lookupReference('longDayRuleCombo').getValue();
//		}
//		else{
//			restViolationRuleDetail.otRuleLongDayId = null;
//		}
//		var otMultiplierDetail = this.lookupReference('otMultiplierForm').getValues();
		
		
		//get Day1-5 ot rule header detail
//		var day1to5_OtHeaderDetail = this.lookupReference('dayCode5Form').getValues();
//		Ext.apply(day1to5_OtHeaderDetail,otMultiplierDetail);
//		//get Day6 ot rule header detail
//		var day6_OtHeaderDetail = this.lookupReference('dayCode6Form').getValues();
//		Ext.apply(day6_OtHeaderDetail,otMultiplierDetail);
//		//get Day7 ot rule header detail
//		var day7_OtHeaderDetail = this.lookupReference('dayCode7Form').getValues();
//		Ext.apply(day7_OtHeaderDetail,otMultiplierDetail);
//		//get Holiday ot rule header detail
//		var dayHoliday_OtHeaderDetail = this.lookupReference('dayCodeHForm').getValues();
//		Ext.apply(dayHoliday_OtHeaderDetail,otMultiplierDetail);
		// creating otRuledetail list
//		var otRuleHeaderDetailDtoList = [];
//		otRuleHeaderDetailDtoList.push(day1to5_OtHeaderDetail);
//		otRuleHeaderDetailDtoList.push(day6_OtHeaderDetail);
//		otRuleHeaderDetailDtoList.push(day7_OtHeaderDetail);
//		otRuleHeaderDetailDtoList.push(dayHoliday_OtHeaderDetail);
		
//		restViolationRuleDetail.otRuleHeaderDetailDtoList = otRuleHeaderDetailDtoList;
		restViolationRuleForm.restViolationRuleDetailDto = restViolationRuleDetail;
		this.formFieldValues = restViolationRuleForm;
		return this.formFieldValues;
	},
	
	/* function to provide the duplicate functionality */
	onDuplicateBtnClick : function(btn) {
		var me = this;
		// prepare request object
		this.formFieldValues = this.prepareRequestObject();
		//get the form values
		var copyRuleName = this.lookupReference('ruleNameField').getValue()+ " - Copy";
		this.formFieldValues.ruleName = copyRuleName;
		this.formFieldValues.restViolationRuleId = null;
		this.formFieldValues.restViolationRuleDetailDto.restViolationRuleDetailId = null;
		this.formFieldValues.restViolationRuleDetailDto.restViolationRuleId = null;
//		var otRuleDetailDtoList = this.formFieldValues.restViolationRuleDetailDto.otRuleHeaderDetailDtoList;
		//if(me.otRuleDetailId != null){
//			for(var i = 0 ; i < otRuleDetailDtoList.length ; i++){
//				otRuleDetailDtoList[i].otRuleDetailId = null;
//				otRuleDetailDtoList[i].otRuleHeaderId = null;
//			} 
		//}
		// code to copy record
		this.showConfirmation('Confirm that you want to copy this row to "'+ copyRuleName + '"?', 'Confirm?',Helper.COPY_OPERATION,
				this.lookupReference('restViolationRulesGrid'),this.lookupReference('restViolationRulesForm').getForm(), me.formFieldValues);
	},
	
	save : function(me){
		var me = this;
//		if(me.currentForm.isValid() && me.isValidContent()){
		if(me.currentForm.isValid()) {
			// update the record
			if (me.formFieldValues.restViolationRuleId != null && me.formFieldValues.restViolationRuleId != '') { 
				me.saveFormDetails(me.currentGrid, me.currentForm, me.formFieldValues, true);
			} else { // new record saving
				me.saveFormDetails(me.currentGrid, me.currentForm, me.formFieldValues, false);
			}
		}
	},
	
	onClearBtnClick : function(){
		this.formFieldValues = '';
		this.restViolationRuleId = null;
		this.currentEffectiveDate = null;
		//Searching the delete button
		var deleteBtn = Ext.ComponentQuery.query('button[text="Delete"]', this.lookupReference('restViolationRulesForm'))[0];
		//Searching the duplicate button
		var duplicateBtn = Ext.ComponentQuery.query('button[text="Duplicate"]', this.lookupReference('restViolationRulesForm'))[0];
		
		if (deleteBtn) {
			//enabling delete button
			deleteBtn.setDisabled(true);
		}
		if (duplicateBtn) {
			//enabling duplicate button
			duplicateBtn.setDisabled(true);
		}
		this.lookupReference('effectiveDateList').getStore().removeAll();
		this.lookupReference('restViolationRulesForm').reset();
	},
	
		
	isValidContent : function(){
		if(parseFloat(this.lookupReference('weekOtAfterField').getValue()) < 24){
			Helper.showMessage('Error','Weekly total hours must be greater than 24',null,Ext.MessageBox.ERROR);
			this.lookupReference('weekOtAfterField').focus();
			return false;
		}
		if((parseFloat(this.lookupReference('default100xField').getValue()) > 0)
		|| (parseFloat(this.lookupReference('default150xField').getValue()) > 0	)
		|| (parseFloat(this.lookupReference('default200xField').getValue()) > 0	)
		){
			if((parseFloat(this.lookupReference('default100xField').getValue()) != 99)
			&& (parseFloat(this.lookupReference('default150xField').getValue()) != 99)
			&& (parseFloat(this.lookupReference('default150xField').getValue()) != 99)
			){
				Helper.showMessage('Error','If Defaults specified, one entry must have 99',null,Ext.MessageBox.ERROR);
				this.lookupReference('default100xField').focus();
				return false;
			}
		}
		else{
			if(parseFloat(this.lookupReference('r1100x').getValue()) == 0){
				Helper.showMessage('Error','When Day 1-5 1X Value is Zero, Defaults must be entered.',null,Ext.MessageBox.ERROR);
				this.lookupReference('default100xField').focus();
				return false;
			}
		}
		
		return true;
	}
});
