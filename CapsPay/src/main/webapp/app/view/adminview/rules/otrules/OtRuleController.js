Ext.define('CapsPay.view.adminview.rules.otrules.OtRuleController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.rules-otrules-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on
	 * respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	requires : ['CapsPay.model.rules.OtRuleDetail'],
	formFieldValues : '',
	otRuleId : null,
	currentEffectiveDate : null,
	
	onEffectiveDateSelect : function(combo, record, eOpts) {
		Helper.showProgressWin('Loading...','Please wait...');
		this.lookupReference('effectiveDate').setValue(record.get('effectiveDate'));
		this.fetchOtRuleHeaderDetail(this.otRuleId, record.get('effectiveDate').toString());
		this.currentEffectiveDate = record.get('effectiveDate');
	},
	
	// On Grid Data selection populate detail form
	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		if (selectedRecord != undefined) {
			Helper.showProgressWin('Loading...','Please wait...');
			var me =  this;
			// store otRuleId
			this.otRuleId = selectedRecord.get('otRuleId');
			//Getting the current form object
			this.currentForm = this.lookupReference('otRulesForm');
			// load record in form
			this.currentForm.reset();
			this.currentForm.loadRecord(selectedRecord);
			// calling this mixin function to enable the toolbar
			// buttons like save/delete/duplicate
			this.enableButtonsOnRecordSelection(this.currentForm);
			
			//Load effective dated rows combo store
			var otRuleEffectiveDateComboStore = this.getStore('otRuleEffectiveDateComboList');
			otRuleEffectiveDateComboStore.getProxy().setExtraParams({
				otRuleId : selectedRecord.get('otRuleId')
			});
			otRuleEffectiveDateComboStore.load(function(records,operation,success) {
				if (success) {
					if (records.length > 0) {
						//load ot rule header detail
						me.fetchOtRuleHeaderDetail(selectedRecord.get('otRuleId'), null);
					}
					
				}
			});
		
		}
	},
	
	fetchOtRuleHeaderDetail : function(otRuleId , effectiveDate) {
		var me = this;
		var paramsObject = '';
		if (effectiveDate ==  null) {
			 paramsObject = {
					 'otRuleId' : otRuleId
					};
		} else {
			 paramsObject =	{
				 'otRuleId' : otRuleId,
				 'effectiveDate' : effectiveDate
				};
		}
		var otRuleHeaderDetailStore = Helper.getStoreObject('otRulesController/getOtRuleHeaderDetails','CapsPay.model.rules.OtRule',paramsObject,false);
		otRuleHeaderDetailStore.load(function(records, operation, success) {
			if (success) {
				Ext.MessageBox.hide();
				if(operation._response.responseText != "" &&  operation._response.responseText != undefined) {
					//ot rule header data
					var otRuleHeaderData = records[0];
					var effectiveDate = new Date();
					if (otRuleHeaderData.get('effectiveDate')) {
						effectiveDate = otRuleHeaderData.get('effectiveDate');
						me.currentEffectiveDate = effectiveDate;
					}
					me.lookupReference('otRuleHeaderForm').loadRecord(otRuleHeaderData);
					me.lookupReference('effectiveDate').setValue(effectiveDate);
					
					//ot rule header detail data
					var otRuleHeaderDetailData = records[0].get('otRuleHeaderDetailDtoList');
					//populate the header detail 
					for (var i = 0; i < otRuleHeaderDetailData.length; i++) {
						var otRuleDetailModel = Ext.create('CapsPay.model.rules.OtRuleDetail');
						Ext.apply(otRuleDetailModel.data,otRuleHeaderDetailData[i]);
						me.lookupReference('otMultiplierForm').loadRecord(otRuleDetailModel);
						if (me.lookupReference('effectiveDateList').getStore().getCount() > 0) {
							var effectiveDateListStore = me.lookupReference('effectiveDateList').getStore();
							var index = effectiveDateListStore.findExact('effectiveDate', effectiveDate);
							if (index > -1) {
								me.lookupReference('effectiveDateList').select(effectiveDateListStore.getAt(index));
							}
						}
						if (otRuleHeaderDetailData[i].dayCode == '5' ) {
							me.lookupReference('dayCode5Form').loadRecord(otRuleDetailModel);
						}
						else if (otRuleHeaderDetailData[i].dayCode == '6' ) {
							me.lookupReference('dayCode6Form').loadRecord(otRuleDetailModel);
						}
						else if (otRuleHeaderDetailData[i].dayCode == '7' ) {
							me.lookupReference('dayCode7Form').loadRecord(otRuleDetailModel);
						}
						else if (otRuleHeaderDetailData[i].dayCode == 'H' ) {
							me.lookupReference('dayCodeHForm').loadRecord(otRuleDetailModel);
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
		if (me.lookupReference('otRulesForm').isValid() && me.isValidContent()) {
		if (this.formFieldValues.otRuleId != '' && this.lookupReference('effectiveDate').getValue() != undefined && effeticeDateListStore.getCount() > 0) {
			if (this.currentEffectiveDate != this.lookupReference('effectiveDate').getRawValue()) {
				var recordIndex = effeticeDateListStore.findExact('effectiveDate', this.lookupReference('effectiveDate').getRawValue());
				if (recordIndex > -1) {
					Helper.showMessage('Information','That effective date already exist - select it from the drop-down before making changes',null,Ext.MessageBox.INFO);
				} else { // create new effective date
					//this.formFieldValues = me.updateDetailId(this.formFieldValues, true);
					me.getConfirmation('Do you want to create a new effective-dated row?','Confirm', me.formFieldValues.otRuleId);
				}
			} else { // update record
				me.save(me);
			}
		}
		else { //new record 
			me.getConfirmation('Do you want to create a new effective-dated row?','Confirm', me.formFieldValues.otRuleId);
		}
		}
			
	},
	
	//Common code to display the confirmation message before submision of form
	getConfirmation : function(confirmationMsg, title, otRuleId) {
		var me = this;
		Ext.Msg.show({
			title : (title != "") ? title : 'Confirm?',
			msg : confirmationMsg,
			buttons : Ext.Msg.YESNO,
			icon : Ext.Msg.QUESTION,
			fn : function(btn) {
				if (btn === 'yes') {
					//submiting the record
					if(otRuleId != '' && otRuleId != undefined) {
						me.formFieldValues = me.updateDetailId(me.formFieldValues, true);
					}
					me.save(me);
				} else {
					if(otRuleId != '' && otRuleId != undefined){
						me.formFieldValues = me.updateDetailId(me.formFieldValues, false);
						me.save(me);
					} else {
						return;
					}
				}
			}

		});
	},
	updateDetailId : function(formValues , isNewRecordWithSameOtRuleId) {
			var otRuleHeaderDetailDtoList = formValues.otRuleHeaderDto.otRuleHeaderDetailDtoList;
			for (var i = 0 ; i < otRuleHeaderDetailDtoList.length ; i++) {
				otRuleHeaderDetailDtoList[i].otRuleDetailId = null;
				if(isNewRecordWithSameOtRuleId) {
					otRuleHeaderDetailDtoList[i].otRuleHeaderId = null;
					formValues.otRuleHeaderDto.otRuleHeaderId = null;
				}
			}
			return formValues;
	},
	
	save : function(me) {
		var me = this;
		if (me.currentForm.isValid() && me.isValidContent()) {
			// update the record
			if (me.formFieldValues.otRuleId != null && me.formFieldValues.otRuleId != '') { 
				me.saveFormDetails(me.currentGrid, me.currentForm, me.formFieldValues, true);
			} else { // new record saving
				me.saveFormDetails(me.currentGrid, me.currentForm, me.formFieldValues, false);
			}
			// clear the effective date combo
			me.lookupReference('effectiveDateList').getStore().removeAll();
		}
	},
	
	onRefreshBtnClick : function(btn) {
		this.lookupReference('effectiveDateList').getStore().removeAll();
		this.reloadGrid(this.lookupReference('otRulesGrid'), this.lookupReference('otRulesForm'));
	},
	
	prepareRequestObject : function() {
		this.currentForm = this.lookupReference('otRulesForm');
		this.currentGrid = this.lookupReference('otRulesGrid');
		var otRuleDetail = this.lookupReference('otRuleDetail').getValues();
		otRuleDetail.isActive = this.lookupReference('isActive').getValue() ? 1 : 0;
		otRuleDetail.isStandardRule = this.lookupReference('isStandardRule').getValue() ? 1 : 0;
		var otRuleHeader = this.lookupReference('otRuleHeaderForm').getValues();
		if (this.lookupReference('longDayRuleCombo').getValue() != null) {
			otRuleHeader.otRuleLongDayId = this.lookupReference('longDayRuleCombo').getValue();
		}
		else {
			otRuleHeader.otRuleLongDayId = null;
		}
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
		var otRuleHeaderDetailDtoList = [];
		otRuleHeaderDetailDtoList.push(day1to5_OtHeaderDetail);
		otRuleHeaderDetailDtoList.push(day6_OtHeaderDetail);
		otRuleHeaderDetailDtoList.push(day7_OtHeaderDetail);
		otRuleHeaderDetailDtoList.push(dayHoliday_OtHeaderDetail);
		otRuleHeader.otRuleHeaderDetailDtoList = otRuleHeaderDetailDtoList;
		otRuleDetail.otRuleHeaderDto = otRuleHeader;
		this.formFieldValues = otRuleDetail;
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
		this.formFieldValues.otRuleId = null;
		this.formFieldValues.otRuleHeaderDto.otRuleHeaderId = null;
		this.formFieldValues.otRuleHeaderDto.otRuleId = null;
		var otRuleDetailDtoList = this.formFieldValues.otRuleHeaderDto.otRuleHeaderDetailDtoList;
		//if (me.otRuleDetailId != null) {
			for (var i = 0 ; i < otRuleDetailDtoList.length ; i++) {
				otRuleDetailDtoList[i].otRuleDetailId = null;
				otRuleDetailDtoList[i].otRuleHeaderId = null;
			} 
		//}
		// code to copy record
		this.showConfirmation('Confirm that you want to copy this row to "'+ copyRuleName + '"?', 'Confirm?',Helper.COPY_OPERATION,
				this.lookupReference('otRulesGrid'),this.lookupReference('otRulesForm').getForm(), me.formFieldValues);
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
	
		
	onClearBtnClick : function() {
		this.formFieldValues = '';
		this.otRuleId = null;
		this.currentEffectiveDate = null;
		//Searching the delete button
		var deleteBtn = Ext.ComponentQuery.query('button[text="Delete"]', this.lookupReference('otRulesForm'))[0];
		//Searching the duplicate button
		var duplicateBtn = Ext.ComponentQuery.query('button[text="Duplicate"]', this.lookupReference('otRulesForm'))[0];
		
		if (deleteBtn) {
			//enabling delete button
			deleteBtn.setDisabled(true);
		}
		if (duplicateBtn) {
			//enabling duplicate button
			duplicateBtn.setDisabled(true);
		}
		this.lookupReference('effectiveDateList').getStore().removeAll();
		this.lookupReference('otRulesForm').reset();
	},
	
		
	isValidContent : function() {
		if (parseFloat(this.lookupReference('weekOtAfterField').getValue()) < 24) {
			Helper.showMessage('Error','Weekly total hours must be greater than 24',null,Ext.MessageBox.ERROR);
			this.lookupReference('weekOtAfterField').focus();
			return false;
		}
		if ((parseFloat(this.lookupReference('default100xField').getValue()) > 0)
		|| (parseFloat(this.lookupReference('default150xField').getValue()) > 0	)
		|| (parseFloat(this.lookupReference('default200xField').getValue()) > 0	)
		) {
			if ((parseFloat(this.lookupReference('default100xField').getValue()) != 99)
			&& (parseFloat(this.lookupReference('default150xField').getValue()) != 99)
			&& (parseFloat(this.lookupReference('default150xField').getValue()) != 99)
			) {
				Helper.showMessage('Error','If Defaults specified, one entry must have 99',null,Ext.MessageBox.ERROR);
				this.lookupReference('default100xField').focus();
				return false;
			}
		}
		else {
			if (parseFloat(this.lookupReference('r1100x').getValue()) == 0) {
				Helper.showMessage('Error','When Day 1-5 1X Value is Zero, Defaults must be entered.',null,Ext.MessageBox.ERROR);
				this.lookupReference('default100xField').focus();
				return false;
			}
		}
		
		return true;
	}
	
	
});
