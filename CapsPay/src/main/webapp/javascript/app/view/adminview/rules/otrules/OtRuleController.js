Ext.define('CapsPay.view.adminview.rules.otrules.OtRuleController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.rules-otrules-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on
	 * respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	formFieldValues : '',
	otRuleHeaderId : null,
	otRuleDetailId : null,
	// On Grid Data selection populate detail form
	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		if (selectedRecord != undefined) {
			var me =  this;
			//Getting the current form object
			this.currentForm = this.lookupReference('otRulesForm');
			// load record in form
			this.currentForm.loadRecord(selectedRecord);
			// calling this mixin function to enable the toolbar
			// buttons like save/delete/duplicate
			this.enableButtonsOnRecordSelection(this.currentForm);
			
			//Load effective dated rows combo store
			var otRuleEffectiveDateComboStore = this.getStore('otRuleEffectiveDateComboList');
			otRuleEffectiveDateComboStore.getProxy().setExtraParams({
				otRuleId : selectedRecord.get('otRuleId')
			});
			otRuleEffectiveDateComboStore.load();
			
			//load ot rule header detail 
			var otRuleHeaderDetailStore = Helper.getStoreObject('otRulesController/getOtRuleHeaderDetails','CapsPay.model.rules.OtRule',{otRuleId : selectedRecord.get('otRuleId')},false);
			otRuleHeaderDetailStore.load(function(records, operation,success) {
				if (success) {
					debugger;
					
					//write code here to populate the header detail 
					//this.formFieldValues = records;
					//me.otRuleHeaderId = null;
					//me.otRuleDetailId = null;
					//me.currentForm.loadRecord(records);
				}
			});
		
		}
	},
	//saving/updating the form
	onSaveBtnClick : function(btn) {
		var me = this;	
		this.currentForm = this.lookupReference('otRulesForm');
		this.currentGrid = this.lookupReference('otRulesGrid');
		var otRuleDetail = this.lookupReference('otRuleDetail').getValues();
		otRuleDetail.isActive = this.lookupReference('isActive').getValue() ? 1 : 0;
		otRuleDetail.isStandardRule = this.lookupReference('isStandardRule').getValue() ? 1 : 0;
		var otRuleHeader = this.lookupReference('otRuleHeaderForm').getValues();
		var otMultiplierDetail = this.lookupReference('otMultiplierForm').getValues();
		
		
		//get Day1-5 ot rule header detail
		var day1to5_OtHeaderDetail = this.lookupReference('dayCode5Form').getValues();
		Ext.apply(day1to5_OtHeaderDetail,otMultiplierDetail);
		//get Day6 ot rule header detail
		var day6_OtHeaderDetail = this.lookupReference('dayCode6Form').getValues();
		Ext.apply(day6_OtHeaderDetail,otMultiplierDetail);
		//get Day7 ot rule header detail
		var day7_OtHeaderDetail = this.lookupReference('dayCode7Form').getValues();
		Ext.apply(day7_OtHeaderDetail,otMultiplierDetail);
		//get Holiday ot rule header detail
		var dayHoliday_OtHeaderDetail = this.lookupReference('dayCodeHForm').getValues();
		Ext.apply(dayHoliday_OtHeaderDetail,otMultiplierDetail);
		// creating otRuledetail list
		var otRuleDetailDtoList = [];
		otRuleDetailDtoList.push(day1to5_OtHeaderDetail);
		otRuleDetailDtoList.push(day6_OtHeaderDetail);
		otRuleDetailDtoList.push(day7_OtHeaderDetail);
		otRuleDetailDtoList.push(dayHoliday_OtHeaderDetail);
		if(this.lookupReference('longDayRuleCombo').getValue() != null){
			otRuleHeader.otRuleLongDayId = this.lookupReference('longDayRuleCombo').getValue();
		}
		else{
			otRuleHeader.otRuleLongDayId = null;
		}
		//updating otRuleId and otruleheaderid in case of update
		if(me.otRuleHeaderId != null){
			otRuleHeader.otRuleHeaderId = me.otRuleHeaderId;
			otRuleHeader.otRuleId = otRuleDetail.otRuleId;
		}
		//updating otruledetailid and otruleheaderid in case of update
		if(me.otRuleDetailId != null){
			for(var i = 0 ; i < otRuleDetailDtoList.length ; i++){
				otRuleDetailDtoList[0].otRuleDetailId = me.otRuleDetailId;
				otRuleDetailDtoList[0].otRuleHeaderId = me.otRuleHeaderId;
			} 
		}
		
		otRuleHeader.otRuleDetailDtoList = otRuleDetailDtoList;
		otRuleDetail.otRuleHeaderDto = otRuleHeader;
		this.formFieldValues = otRuleDetail;
		
		// checking effective date exists or not
		var effeticeDateListStore = this.lookupReference('effectiveDateList').getStore();
		if(this.lookupReference('effectiveDate').getValue() != undefined && effeticeDateListStore.getCount() > 0){
			var recordIndex = effeticeDateListStore.findExact('effectiveDate', this.lookupReference('effectiveDate').getRawValue());
			if(recordIndex > -1){
				helper.showMessage('Information','That effective date already exist - select it from the drop-down before making changes',null,Ext.MessageBox.INFO)
			} else {
				Helper.showConfirmation('Do you want to create a new effective-dated row?','Confirm',me.save);
			}
		}
		else{
			me.save();
		}
			
	},
	
	
	/* function to provide the duplicate functionality */
	onDuplicateBtnClick : function(btn) {
		var me = this;
		me.otRuleDetailId = null;
		me.otRuleHeaderId = null;
		//get the form values
		var copyRuleName = this.lookupReference('ruleNameField').getValue()+ " - Copy";
		this.formFieldValues.ruleName = copyRuleName;
		this.formFieldValues.otRuleId = null;
		this.formFieldValues.otRuleHeaderDto.otRuleHeaderId = null;
		this.formFieldValues.otRuleHeaderDto.otRuleId = null;
		var otRuleDetailDtoList = this.formFieldValues.otRuleHeaderDto.otRuleDetailDtoList;
		if(me.otRuleDetailId != null){
			for(var i = 0 ; i < otRuleDetailDtoList.length ; i++){
				otRuleDetailDtoList[0].otRuleDetailId = me.otRuleDetailId;
				otRuleDetailDtoList[0].otRuleHeaderId = me.otRuleHeaderId;
			} 
		}
		// code to copy record
		this.showConfirmation('Confirm that you want to copy this row to "'+ copyRuleName + '"?', 'Confirm?',Helper.COPY_OPERATION,
				this.lookupReference('otRulesGrid'),this.lookupReference('otRulesForm').getForm(), me.formFieldValues);
	},
	
	save : function(){
		var me = this;
		if(me.currentForm.isValid() && me.isValidContent()){
			// update the record
			if (me.formFieldValues.otRuleId != null && me.formFieldValues.otRuleId != '') { 
				me.saveFormDetails(me.currentGrid, me.currentForm, me.formFieldValues, true);
			} else { // new record saving
				me.saveFormDetails(me.currentGrid, me.currentForm, me.formFieldValues, false);
			}
		}
	},
	
	onClearBtnClick : function(){
		this.formFieldValues = '';
		this.otRuleHeaderId = null;
		this.otRuleDetailId = null;
		this.lookupReference('otRulesForm').reset();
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
