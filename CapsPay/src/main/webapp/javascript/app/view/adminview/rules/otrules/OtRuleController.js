Ext.define('CapsPay.view.adminview.rules.otrules.OtRuleController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.rules-otrules-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on
	 * respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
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
					//me.currentForm.loadRecord(records);
				}
			});
		
		}
	},
	//saving/updating the form
	onSaveBtnClick : function(btn) {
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
		
		otRuleHeader.otRuleDetailDtoList = otRuleDetailDtoList;
		otRuleDetail.otRuleHeaderDto = otRuleHeader;
		var formFieldValues = otRuleDetail;
		
		// update the record
		if (formFieldValues.otRuleId != null && formFieldValues.otRuleId != '') { 
			this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, true);
		} else { // new record saving
			this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, false);
		}
	
	}
});
