Ext.define('CapsPay.view.adminview.rules.otlongdayrule.OtLongDayRuleController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.rules-otlongdayrule-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on
	 * respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	requires : [ 'CapsPay.model.rules.OtLongDayRuleDetail','CapsPay.model.rules.OtLongDayRule' ],
	formFieldValues : '',
	otLongDayRuleId : null,
	currentEffectiveDate : null,
	
	onEffectiveDateSelect : function(combo, record, eOpts) {
		Helper.showProgressWin('Loading...','Please wait...');
		this.lookupReference('effectiveDate').setValue(record.get('effectiveDate'));
		this.fetchOtLongDayDetail(this.otLongDayRuleId, record.get('effectiveDate').toString());
		this.currentEffectiveDate = record.get('effectiveDate');
	},
	
	// On Grid Data selection populate detail form
	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		if (selectedRecord != undefined) {
			Helper.showProgressWin('Loading...','Please wait...');
			var me =  this;
			// store otLongDayRuleId
			this.otLongDayRuleId = selectedRecord.get('otLongDayRuleId');
			//Getting the current form object
			this.currentForm = this.lookupReference('otLongDayRuleForm');
			// load record in form
			this.currentForm.reset();
			this.currentForm.loadRecord(selectedRecord);
			// calling this mixin function to enable the toolbar
			// buttons like save/delete/duplicate
			this.enableButtonsOnRecordSelection(this.currentForm);
			
			//Load effective dated rows combo store
			var otLongDayRuleEfectiveDateComboStore = this.getStore('otLongDayRuleEfectiveDateComboList');
			otLongDayRuleEfectiveDateComboStore.getProxy().setExtraParams({
				otLongDayRuleId : selectedRecord.get('otLongDayRuleId')
			});
			otLongDayRuleEfectiveDateComboStore.load(function(records,operation,success) {
				if (success) {
					if (records.length > 0) {
						//load ot long day rule detail
						me.fetchOtLongDayDetail(selectedRecord.get('otLongDayRuleId'), null);
					}
				}
			});
		}
	},
	
	fetchOtLongDayDetail : function(otLongDayRuleId , effectiveDate) {
		var me = this;
		var paramsObject = '';
		if (effectiveDate ==  null) {
			 paramsObject = {
					 'otLongDayRuleId' : otLongDayRuleId
					};
		} else {
			 paramsObject =	{
				 'otLongDayRuleId' : otLongDayRuleId,
				 'effectiveDate' : effectiveDate
				};
		}
		var otLongDayDetailStore = Helper.getStoreObject('otLongDayRuleController/getOTLongDayRuleDetailList','CapsPay.model.rules.OtLongDayRule',paramsObject,false);
		otLongDayDetailStore.load(function(records, operation, success) {
			if (success) {
				Ext.MessageBox.hide();
				if(operation._response.responseText != "" &&  operation._response.responseText != undefined) {
					var otLongDayDetailData = records;
					if (otLongDayDetailData) {
						var effectiveDate = new Date();
						//populate the ot long day detail  
						for(var i = 0; i < otLongDayDetailData.length; i++) {
							var otLongDayDetailModel = Ext.create('CapsPay.model.rules.OtLongDayRuleDetail');
							Ext.apply(otLongDayDetailModel.data,otLongDayDetailData[i].data);
							if (otLongDayDetailModel.get('effectiveDate')) {
								effectiveDate = otLongDayDetailModel.get('effectiveDate');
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
							if (otLongDayDetailData[i].data.bandNumber == '1' ) {
								me.lookupReference('bandNumber1Form').loadRecord(otLongDayDetailModel);
							}
							else if (otLongDayDetailData[i].data.bandNumber == '2' ) {
								me.lookupReference('bandNumber2Form').loadRecord(otLongDayDetailModel);
							}
							else if (otLongDayDetailData[i].data.bandNumber == '3' ) {
								me.lookupReference('bandNumber3Form').loadRecord(otLongDayDetailModel);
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
		if (me.currentForm.isValid() && me.isValidContent()) {
		if (this.formFieldValues.otLongDayRuleId != '' && this.lookupReference('effectiveDate').getValue() != undefined && effeticeDateListStore.getCount() > 0) {
			if (this.currentEffectiveDate != this.lookupReference('effectiveDate').getRawValue()) {
				var recordIndex = effeticeDateListStore.findExact('effectiveDate', this.lookupReference('effectiveDate').getRawValue());
				if (recordIndex > -1) {
					Helper.showMessage('Information','That effective date already exist - select it from the drop-down before making changes',null,Ext.MessageBox.INFO);
				} else { // create new effective date
					//this.formFieldValues = me.updateDetailId(this.formFieldValues, true);
					me.getConfirmation('Do you want to create a new effective-dated row?','Confirm' , me.formFieldValues.otLongDayRuleId);
				}
			} else { // update record
				me.save(me);
			}
		}
		else{ //new record 
			me.getConfirmation('Do you want to create a new effective-dated row?','Confirm' , me.formFieldValues.otLongDayRuleId);
		}
		}
	},
	
	//Common code to display the confirmation message before submision of form
	getConfirmation : function(confirmationMsg, title, otLongDayRuleId) {
		var me = this;
		Ext.Msg.show({
			title : (title != "") ? title : 'Confirm?',
			msg : confirmationMsg,
			buttons : Ext.Msg.YESNO,
			icon : Ext.Msg.QUESTION,
			fn : function(btn) {
				if (btn === 'yes') {
					//submiting the record
					if(otLongDayRuleId != '' && otLongDayRuleId != undefined) {
						me.formFieldValues = me.updateDetailId(me.formFieldValues, true);
					}
					me.save(me);
				} else {
					if(otLongDayRuleId != '' && otLongDayRuleId != undefined){
						me.formFieldValues = me.updateDetailId(me.formFieldValues, false);
						me.save(me);
					} else {
						return;
					}
				}
			}

		});
	},
	updateDetailId : function(formValues , isNewRecordUnderSameOtLongDayRuleId) {
		if (isNewRecordUnderSameOtLongDayRuleId) {
			var otLongDayRuleDetailDtoList = formValues.otLongDayRuleDetailDtoList;
			for(var i = 0 ; i < otLongDayRuleDetailDtoList.length ; i++) {
				otLongDayRuleDetailDtoList[i].otLongDayRuleDetailId = null;
			} 
		}
		return formValues;
	},
	
	prepareRequestObject : function() {
		this.currentForm = this.lookupReference('otLongDayRuleForm');
		this.currentGrid = this.lookupReference('otLongDayRuleGrid');
		var otLongDayDetail = this.lookupReference('otLongDayRuleInfoForm').getValues();
		var effectiveDate = this.lookupReference('effectiveDate').getRawValue();
		//get band number 1 detail
		var band1Detail = this.lookupReference('bandNumber1Form').getValues();
		band1Detail.effectiveDate = effectiveDate;
		//get band number 2 detail
		var band2Detail = this.lookupReference('bandNumber2Form').getValues();
		band2Detail.effectiveDate = effectiveDate;
		//get band number 3 detail
		var band3Detail = this.lookupReference('bandNumber3Form').getValues();
		band3Detail.effectiveDate = effectiveDate;
		// creating ot long day rule Detail List
		var otLongDayRuleDetailList = [];
		otLongDayRuleDetailList.push(band1Detail);
		otLongDayRuleDetailList.push(band2Detail);
		otLongDayRuleDetailList.push(band3Detail);
		otLongDayDetail.otLongDayRuleDetailDtoList = otLongDayRuleDetailList;
		this.formFieldValues = otLongDayDetail;
		return this.formFieldValues;
	},
	
	/* function to provide the duplicate functionality */
	onDuplicateBtnClick : function(btn) {
		var me = this;
		// prepare request object
		this.formFieldValues = this.prepareRequestObject();
		//get the form values
		var copyLongDayName = this.lookupReference('longDayNameField').getValue()+ " - Copy";
		this.formFieldValues.longDayName = copyLongDayName;
		this.formFieldValues.otLongDayRuleId = null;
		var otLongDayRuleDetailList = this.formFieldValues.otLongDayRuleDetailDtoList;
		//if (me.otLongDayRuleDetailId != null) {
			for(var i = 0 ; i < otLongDayRuleDetailList.length ; i++) {
				otLongDayRuleDetailList[i].otLongDayRuleId = null;
				otLongDayRuleDetailList[i].otLongDayRuleDetailId = null;
			} 
		//}
		// code to copy record
		this.showConfirmation('Confirm that you want to copy this row to "'+ copyLongDayName + '"?', 'Confirm?',Helper.COPY_OPERATION,
				this.lookupReference('otLongDayRuleGrid'),this.lookupReference('otLongDayRuleForm').getForm(), me.formFieldValues);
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
	
	save : function(controller) {
		var me = controller;
		if (me.currentForm.isValid() && me.isValidContent()) {
			// update the record
			if (me.formFieldValues.otLongDayRuleId != null && me.formFieldValues.otLongDayRuleId != '') { 
				me.saveFormDetails(me.currentGrid, me.currentForm, me.formFieldValues, true);
			} else { // new record saving
				me.saveFormDetails(me.currentGrid, me.currentForm, me.formFieldValues, false);
			}
			
			// clear the effective date combo
			me.lookupReference('effectiveDateList').getStore().removeAll();
		}
	},
	
	onClearBtnClick : function() {
		this.formFieldValues = '';
		this.otLongDayRuleId = null;
		this.currentEffectiveDate = null;
		//Searching the delete button
		var deleteBtn = Ext.ComponentQuery.query('button[text="Delete"]', this.lookupReference('otLongDayRuleForm'))[0];
		//Searching the duplicate button
		var duplicateBtn = Ext.ComponentQuery.query('button[text="Duplicate"]', this.lookupReference('otLongDayRuleForm'))[0];
		
		if (deleteBtn) {
			//enabling delete button
			deleteBtn.setDisabled(true);
		}
		if (duplicateBtn) {
			//enabling duplicate button
			duplicateBtn.setDisabled(true);
		}
		this.lookupReference('effectiveDateList').getStore().removeAll();
		this.lookupReference('otLongDayRuleForm').reset();
	},
	
	onRefreshBtnClick : function(btn) {
		this.lookupReference('effectiveDateList').getStore().removeAll();
		this.reloadGrid(this.lookupReference('otLongDayRuleGrid'), this.lookupReference('otLongDayRuleForm'));
	},
	
	isValidContent : function() { 
			if ((this.lookupReference('day5TypeCombo').getRawValue() == 'DAY')) {
				if (!(this.lookupReference('day5PenaltyCombo').getRawValue() == 'GUAR') && !(this.lookupReference('day5PenaltyCombo').getRawValue() == 'MC')) {
					Helper.showMessage('Error','Band 1 Day 1- 5, Only valid options for Day are GUAR and MC',null,Ext.MessageBox.ERROR);
					return false;
				}
			}
			if ((this.lookupReference('day5TypeCombo').getRawValue() == 'HOUR')) {
				if ((this.lookupReference('day5PenaltyCombo').getRawValue() == 'GUAR') && (this.lookupReference('day5PenaltyCombo').getRawValue() == 'MC')) {
					Helper.showMessage('Error','Band 1 Day 1- 5, GUAR and MC are not valid options for Hour',null,Ext.MessageBox.ERROR);
					return false;
				}
			}
			if ((this.lookupReference('day6TypeCombo').getRawValue() == 'DAY')) {
				if (!(this.lookupReference('day6PenaltyCombo').getRawValue() == 'GUAR') && !(this.lookupReference('day6PenaltyCombo').getRawValue() == 'MC')) {
					Helper.showMessage('Error','Band 1 Day 6, Only valid options for Day are GUAR and MC',null,Ext.MessageBox.ERROR);
					return false;
				}
			}
			if ((this.lookupReference('day6TypeCombo').getRawValue() == 'HOUR')) {
				if ((this.lookupReference('day6PenaltyCombo').getRawValue() == 'GUAR') && (this.lookupReference('day6PenaltyCombo').getRawValue() == 'MC')) {
					Helper.showMessage('Error','Band 1 Day 6, GUAR and MC are not valid options for Hour',null,Ext.MessageBox.ERROR);
					return false;
				}
			}
			if ((this.lookupReference('day7TypeCombo').getRawValue() == 'DAY')) {
				if (!(this.lookupReference('day7PenaltyCombo').getRawValue() == 'GUAR') && !(this.lookupReference('day7PenaltyCombo').getRawValue() == 'MC')) {
					Helper.showMessage('Error','Band 1 Day 7, Only valid options for Day are GUAR and MC',null,Ext.MessageBox.ERROR);
					return false;
				}
			}
			if ((this.lookupReference('day7TypeCombo').getRawValue() == 'HOUR')) {
				if ((this.lookupReference('day7PenaltyCombo').getRawValue() == 'GUAR') && (this.lookupReference('day7PenaltyCombo').getRawValue() == 'MC')) {
					Helper.showMessage('Error','Band 1 Day 7, GUAR and MC are not valid options for Hour',null,Ext.MessageBox.ERROR);
					return false;
				}
			}
			if ((this.lookupReference('holidayTypeCombo').getRawValue() == 'DAY')) {
				if (!(this.lookupReference('holidayPenaltyCombo').getRawValue() == 'GUAR') && !(this.lookupReference('holidayPenaltyCombo').getRawValue() == 'MC')) {
					Helper.showMessage('Error','Band 1 Holiday, Only valid options for Day are GUAR and MC',null,Ext.MessageBox.ERROR);
					return false;
				}
			}
			if ((this.lookupReference('holidayTypeCombo').getRawValue() == 'DAY')) {
				if (!(this.lookupReference('holidayPenaltyCombo').getRawValue() == 'GUAR') && !(this.lookupReference('holidayPenaltyCombo').getRawValue() == 'MC')) {
					Helper.showMessage('Error','Band 1 Holiday, GUAR and MC are not valid options for Hour',null,Ext.MessageBox.ERROR);
					return false;
				}
			}
			
			if ((this.lookupReference('day5TypeCombo1').getRawValue() == 'DAY')) {
				if (!(this.lookupReference('day5PenaltyCombo1').getRawValue() == 'GUAR') && !(this.lookupReference('day5PenaltyCombo1').getRawValue() == 'MC')) {
					Helper.showMessage('Error','Band 1 Day 1- 5, Only valid options for Day are GUAR and MC',null,Ext.MessageBox.ERROR);
					return false;
				}
			}
			if ((this.lookupReference('day5TypeCombo1').getRawValue() == 'HOUR')) {
				if ((this.lookupReference('day5PenaltyCombo1').getRawValue() == 'GUAR') && (this.lookupReference('day5PenaltyCombo1').getRawValue() == 'MC')) {
					Helper.showMessage('Error','Band 1 Day 1- 5, GUAR and MC are not valid options for Hour',null,Ext.MessageBox.ERROR);
					return false;
				}
			}
			if ((this.lookupReference('day6TypeCombo1').getRawValue() == 'DAY')) {
				if (!(this.lookupReference('day6PenaltyCombo1').getRawValue() == 'GUAR') && !(this.lookupReference('day6PenaltyCombo1').getRawValue() == 'MC')) {
					Helper.showMessage('Error','Band 1 Day 6, Only valid options for Day are GUAR and MC',null,Ext.MessageBox.ERROR);
					return false;
				}
			}
			if ((this.lookupReference('day6TypeCombo1').getRawValue() == 'HOUR')) {
				if ((this.lookupReference('day6PenaltyCombo1').getRawValue() == 'GUAR') && (this.lookupReference('day6PenaltyCombo1').getRawValue() == 'MC')) {
					Helper.showMessage('Error','Band 1 Day 6, GUAR and MC are not valid options for Hour',null,Ext.MessageBox.ERROR);
					return false;
				}
			}
			if ((this.lookupReference('day7TypeCombo1').getRawValue() == 'DAY')) {
				if (!(this.lookupReference('day7PenaltyCombo1').getRawValue() == 'GUAR') && !(this.lookupReference('day7PenaltyCombo1').getRawValue() == 'MC')) {
					Helper.showMessage('Error','Band 1 Day 7, Only valid options for Day are GUAR and MC',null,Ext.MessageBox.ERROR);
					return false;
				}
			}
			if ((this.lookupReference('day7TypeCombo1').getRawValue() == 'HOUR')) {
				if ((this.lookupReference('day7PenaltyCombo1').getRawValue() == 'GUAR') && (this.lookupReference('day7PenaltyCombo1').getRawValue() == 'MC')) {
					Helper.showMessage('Error','Band 1 Day 7, GUAR and MC are not valid options for Hour',null,Ext.MessageBox.ERROR);
					return false;
				}
			}
			if ((this.lookupReference('holidayTypeCombo1').getRawValue() == 'DAY')) {
				if (!(this.lookupReference('holidayPenaltyCombo1').getRawValue() == 'GUAR') && !(this.lookupReference('holidayPenaltyCombo1').getRawValue() == 'MC')) {
					Helper.showMessage('Error','Band 1 Holiday, Only valid options for Day are GUAR and MC',null,Ext.MessageBox.ERROR);
					return false;
				}
			}
			if ((this.lookupReference('holidayTypeCombo1').getRawValue() == 'DAY')) {
				if (!(this.lookupReference('holidayPenaltyCombo1').getRawValue() == 'GUAR') && !(this.lookupReference('holidayPenaltyCombo1').getRawValue() == 'MC')) {
					Helper.showMessage('Error','Band 1 Holiday, GUAR and MC are not valid options for Hour',null,Ext.MessageBox.ERROR);
					return false;
				}
			}
			
			if ((this.lookupReference('day5TypeCombo2').getRawValue() == 'DAY')) {
				if (!(this.lookupReference('day5PenaltyCombo2').getRawValue() == 'GUAR') && !(this.lookupReference('day5PenaltyCombo2').getRawValue() == 'MC')) {
					Helper.showMessage('Error','Band 1 Day 1- 5, Only valid options for Day are GUAR and MC',null,Ext.MessageBox.ERROR);
					return false;
				}
			}
			if ((this.lookupReference('day5TypeCombo2').getRawValue() == 'HOUR')) {
				if ((this.lookupReference('day5PenaltyCombo2').getRawValue() == 'GUAR') && (this.lookupReference('day5PenaltyCombo2').getRawValue() == 'MC')) {
					Helper.showMessage('Error','Band 1 Day 1- 5, GUAR and MC are not valid options for Hour',null,Ext.MessageBox.ERROR);
					return false;
				}
			}
			if ((this.lookupReference('day6TypeCombo2').getRawValue() == 'DAY')) {
				if (!(this.lookupReference('day6PenaltyCombo2').getRawValue() == 'GUAR') && !(this.lookupReference('day6PenaltyCombo2').getRawValue() == 'MC')) {
					Helper.showMessage('Error','Band 1 Day 6, Only valid options for Day are GUAR and MC',null,Ext.MessageBox.ERROR);
					return false;
				}
			}
			if ((this.lookupReference('day6TypeCombo2').getRawValue() == 'HOUR')) {
				if ((this.lookupReference('day6PenaltyCombo2').getRawValue() == 'GUAR') && (this.lookupReference('day6PenaltyCombo2').getRawValue() == 'MC')) {
					Helper.showMessage('Error','Band 1 Day 6, GUAR and MC are not valid options for Hour',null,Ext.MessageBox.ERROR);
					return false;
				}
			}
			if ((this.lookupReference('day7TypeCombo2').getRawValue() == 'DAY')) {
				if (!(this.lookupReference('day7PenaltyCombo2').getRawValue() == 'GUAR') && !(this.lookupReference('day7PenaltyCombo2').getRawValue() == 'MC')) {
					Helper.showMessage('Error','Band 1 Day 7, Only valid options for Day are GUAR and MC',null,Ext.MessageBox.ERROR);
					return false;
				}
			}
			if ((this.lookupReference('day7TypeCombo2').getRawValue() == 'HOUR')) {
				if ((this.lookupReference('day7PenaltyCombo2').getRawValue() == 'GUAR') && (this.lookupReference('day7PenaltyCombo2').getRawValue() == 'MC')) {
					Helper.showMessage('Error','Band 1 Day 7, GUAR and MC are not valid options for Hour',null,Ext.MessageBox.ERROR);
					return false;
				}
			}
			if ((this.lookupReference('holidayTypeCombo2').getRawValue() == 'DAY')) {
				if (!(this.lookupReference('holidayPenaltyCombo2').getRawValue() == 'GUAR') && !(this.lookupReference('holidayPenaltyCombo2').getRawValue() == 'MC')) {
					Helper.showMessage('Error','Band 1 Holiday, Only valid options for Day are GUAR and MC',null,Ext.MessageBox.ERROR);
					return false;
				}
			}
			if ((this.lookupReference('holidayTypeCombo2').getRawValue() == 'DAY')) {
				if (!(this.lookupReference('holidayPenaltyCombo2').getRawValue() == 'GUAR') && !(this.lookupReference('holidayPenaltyCombo2').getRawValue() == 'MC')) {
					Helper.showMessage('Error','Band 1 Holiday, GUAR and MC are not valid options for Hour',null,Ext.MessageBox.ERROR);
					return false;
				}
			}
		return true;
	}
});
