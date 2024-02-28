Ext.define('CapsPay.view.adminview.rules.otrules.OtRuleController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.rules-otrules-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on respective button click
	 */
	mixins : ['CapsPay.util.CommonToolbarFunction'],
	requires : ['CapsPay.model.rules.OtRuleDetail', 'CapsPay.model.rules.OtRuleDetailMultiplier'],
	formFieldValues : '',
	otRuleId : null,
	currentEffectiveDate : null,

	init : function(view) {
		console.log('init-otrule');
		this.createInitialDetailRecord();
	},

	createInitialDetailRecord : function() {
		var controller = this, me = controller.getView();

		me.nextMultiplier = 8;
		var multiplierCount = me.nextMultiplier;
		var dayCodes = ['5', '6', '7', 'H'];
		var otRuleHeaderForm = me.lookupReference('otRuleHeaderForm');
		var otMultiplierForm = me.lookupReference('otMultiplierForm');
		// Create First row of Multiplier Form
		var otRuleDetailModel = Ext.create('CapsPay.model.rules.OtRuleDetail');
		otRuleDetailModel.set('otRuleDetailId', 0);
		// otRuleDetailId
		// ruleMultiplierDetailId
		otMultiplierForm.loadRecord(otRuleDetailModel);
		var detailRecords = [];
		for (var i = 0; i < dayCodes.length; i++ ) {
			var dayCode = dayCodes[i];

			var otRuleDetailModel = Ext.create('CapsPay.model.rules.OtRuleDetail');
			var multipliers = [];
			for (var j = 0; j < multiplierCount; j++ ) {
				var multiplierDetail = Ext.create('CapsPay.model.rules.OtRuleDetailMultiplier');
				multiplierDetail.set('ruleMultiplierDetailId', 0);
				multiplierDetail.set('ruleSortIndex', j + 1);
				multipliers.push(multiplierDetail.data);
			}
			otRuleDetailModel.set('otRuleMultiplierDetailList', multipliers);

			otRuleDetailModel.set('dayCode', dayCode);
			otRuleDetailModel.set('otRuleDetailId', 0);
			var dayCodeFormId = 'dayCode' + dayCode + 'Form';
			var dayCodeForm = me.lookupReference(dayCodeFormId);

			dayCodeForm.loadRecord(otRuleDetailModel);
			detailRecords.push(otRuleDetailModel.data);
			controller.toggleOtMultipliers(multiplierCount, dayCodeForm, otMultiplierForm);
		}

		otRuleHeaderForm.detailRecord = detailRecords;
	},

	onEffectiveDateSelect : function(combo, record, eOpts) {
		var me = this;
		Helper.showProgressWin('Loading...', 'Please wait...');
		me.lookupReference('effectiveDate').setValue(record.get('effectiveDate'));
		me.fetchOtRuleHeaderDetail(me.otRuleId, record.get('effectiveDate').toString());
		me.currentEffectiveDate = record.get('effectiveDate');
	},

	// On Grid Data selection populate detail form
	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		if (selectedRecord != undefined) {
			Helper.showProgressWin('Loading...', 'Please wait...');
			var me = this;
			// store otRuleId
			me.otRuleId = selectedRecord.get('otRuleId');
			// Getting the current form object
			me.currentForm = me.lookupReference('otRulesForm');
			// load record in form
			me.currentForm.reset();
			me.currentForm.loadRecord(selectedRecord);
			// TODO: Build a custom load method.
			// calling this mixin function to enable the toolbar
			// buttons like save/delete/duplicate
			me.enableButtonsOnRecordSelection(me.currentForm);
			me.nextMultiplier = 8; // Reset it to 8

			// Load effective dated rows combo store
			var otRuleEffectiveDateComboStore = me.getStore('otRuleEffectiveDateComboList');
			otRuleEffectiveDateComboStore.getProxy().setExtraParams({
				otRuleId : selectedRecord.get('otRuleId')
			});
			otRuleEffectiveDateComboStore.load(function(records, operation, success) {
				if (success) {
					if (records.length > 0) {
						// load ot rule header detail
						me.fetchOtRuleHeaderDetail(selectedRecord.get('otRuleId'), null);
					}
				}
			});
		}
	},

	fetchOtRuleHeaderDetail : function(otRuleId, effectiveDate) {
		var me = this;
		var paramsObject = '';
		if (effectiveDate == null) {
			paramsObject = {
				'otRuleId' : otRuleId
			};
		} else {
			paramsObject = {
				'otRuleId' : otRuleId,
				'effectiveDate' : effectiveDate
			};
		}
		var otRuleHeaderDetailStore = Helper.getStoreObject('otRulesController/getOtRuleHeaderDetails', 'CapsPay.model.rules.OtRule', paramsObject, false);

		otRuleHeaderDetailStore.load(function(records, operation, success) {
			if (success) {
				Ext.MessageBox.hide();
				if (operation._response.responseText != "" && operation._response.responseText != undefined) {
					// ot rule header data
					var otRuleHeaderData = records[0];
					if (otRuleHeaderData.get('splitWeeklyOt') == 1) {
						me.lookupReference('r2Multiplier').hide();
						me.lookupReference('r3Multiplier').hide();
						me.lookupReference('r2MultiplierDup').show();
						me.lookupReference('r3MultiplierDup').show();
					} else {
						me.lookupReference('r2Multiplier').show();
						me.lookupReference('r3Multiplier').show();
						me.lookupReference('r2MultiplierDup').hide();
						me.lookupReference('r3MultiplierDup').hide();
					}
					var effectiveDate = new Date();
					if (otRuleHeaderData.get('effectiveDate')) {
						effectiveDate = otRuleHeaderData.get('effectiveDate');
						me.currentEffectiveDate = effectiveDate;
					}
					var otRuleHeaderForm = me.lookupReference('otRuleHeaderForm');
					otRuleHeaderForm.loadRecord(otRuleHeaderData);
					me.lookupReference('effectiveDate').setValue(effectiveDate);

					// ot rule header detail data
					var otRuleHeaderDetailData = records[0].get('otRuleHeaderDetailDtoList');

					otRuleHeaderForm.detailRecord = otRuleHeaderDetailData;
					// populate the header detail
					var otMultiplierForm = me.lookupReference('otMultiplierForm');

					var otRuleDetailModel = Ext.create('CapsPay.model.rules.OtRuleDetail');
					Ext.apply(otRuleDetailModel.data, otRuleHeaderDetailData[0]);
					otMultiplierForm.loadRecord(otRuleDetailModel);

					if (me.lookupReference('effectiveDateList').getStore().getCount() > 0) {
						var effectiveDateListStore = me.lookupReference('effectiveDateList').getStore();
						var index = effectiveDateListStore.findExact('effectiveDate', effectiveDate);
						if (index > -1) {
							me.lookupReference('effectiveDateList').select(effectiveDateListStore.getAt(index));
						}
					}
					var multiplierCount = 0;
					if (otRuleDetailModel.get('otRuleMultiplierDetailList') && otRuleDetailModel.get('otRuleMultiplierDetailList').length > 0) {
						otRuleDetailModel.get('otRuleMultiplierDetailList').forEach(function(rec) {
							if (rec.ruleSortIndex >= 2) {
								if (otRuleHeaderData.get('splitWeeklyOt') == 1 && rec.ruleSortIndex <= 3) {
									var multiplierFieldId = 'r' + rec.ruleSortIndex + 'MultiplierDup';
									var rMultiplier = otMultiplierForm.getForm().findField(multiplierFieldId);
								} else {
									var multiplierFieldId = 'r' + rec.ruleSortIndex + 'Multiplier';
									var rMultiplier = otMultiplierForm.getForm().findField(multiplierFieldId);
								}
								if (rMultiplier)
									rMultiplier.setValue(rec.ruleMultiplier);
							}
							multiplierCount++;
						});
						me.nextMultiplier = multiplierCount;
					} else {
						otMultiplierForm.reset();
						me.lookupReference('dayCode5Form').reset();
						me.lookupReference('dayCode6Form').reset();
						me.lookupReference('dayCode7Form').reset();
						me.splitWeeklyOtsplitWeeklyOt('dayCodeHForm').reset();
					}

					for (var i = 0; i < otRuleHeaderDetailData.length; i++ ) {
						var otRuleDetailModel = Ext.create('CapsPay.model.rules.OtRuleDetail');
						Ext.apply(otRuleDetailModel.data, otRuleHeaderDetailData[i]);
						var dayCode = otRuleDetailModel.get('dayCode');
						var dayCodeFormId = 'dayCode' + dayCode + 'Form';
						var dayCodeForm = me.lookupReference(dayCodeFormId);
						// console.log(otRuleDetailModel);
						dayCodeForm.loadRecord(otRuleDetailModel);

						me.toggleOtMultipliers(multiplierCount, dayCodeForm, otMultiplierForm);

						otRuleDetailModel.get('otRuleMultiplierDetailList').forEach(function(rec) {
							if (rec) {
								var hourFieldId = 'r' + rec.ruleSortIndex + 'Hours', hourField = dayCodeForm.getForm().findField(hourFieldId);
								if (hourField)
									hourField.setValue(rec.ruleHours);
							}
						});
					}
					// me.toggleOtMultiplierColumn(13);
				}
			}
		});

	},

	toggleOtMultipliers : function(multiplierCount, dayCodeForm, otMultiplierForm) {
		// if (multiplierCount > 8) {
		// var otMultiplierForm = me.lookupReference('otMultiplierForm');
		for (var i = 9; i <= 13; i++ ) {
			var isShow = i <= multiplierCount ? true : false;
			var multiplierFieldId = 'r' + i + 'Multiplier';
			var rMultiplier = otMultiplierForm.getForm().findField(multiplierFieldId);
			if (rMultiplier)
				rMultiplier.setVisible(isShow);

			var hourFieldId = 'r' + i + 'Hours', hourField = dayCodeForm.getForm().findField(hourFieldId);
			if (hourField) {
				hourField.setVisible(isShow);
			}
		}
		// } else
	},

	toggleOtMultiplierColumn : function(index) {
		var me = this;
		if (r < 8 && r > 13)
			return;
		// if (me) {
		var otMultiplierForm = me.lookupReference('otMultiplierForm');
		for (var r = 8; r <= index; r++ ) {
			var multiplierFieldId = 'r' + r + 'Multiplier';
			var hourFieldId = 'r' + r + 'Hours';

			if (otMultiplierForm) {
				var rMultiplier = otMultiplierForm.getForm().findField(multiplierFieldId);
				if (rMultiplier)
					rMultiplier.setVisible(true);
			}
			var dayCodes = ['5', '6', '7', 'H'];

			for (var i = 0; i < dayCodes.length; i++ ) {
				var dayCodeFormId = 'dayCode' + dayCodes[i] + 'Form';
				var dayCodeForm = me.lookupReference(dayCodeFormId);

				if (dayCodeForm) {
					hourField = dayCodeForm.getForm().findField(hourFieldId);
					if (hourField) {
						hourField.setVisible(true);
					}
				}
			}
		}
	},

	// saving/updating the form
	onSaveBtnClick : function(btn) {
		var me = this;
		me.formFieldValues = me.prepareRequestObject();
		// checking effective date exists or not
		var effeticeDateListStore = me.lookupReference('effectiveDateList').getStore();
		if (me.lookupReference('otRulesForm').isValid() && me.isValidContent()) {
			if (me.formFieldValues.otRuleId != '' && me.lookupReference('effectiveDate').getValue() != undefined && effeticeDateListStore.getCount() > 0) {
				if (me.currentEffectiveDate != me.lookupReference('effectiveDate').getRawValue()) {
					var recordIndex = effeticeDateListStore.findExact('effectiveDate', me.lookupReference('effectiveDate').getRawValue());
					if (recordIndex > -1) {
						Helper.showMessage('Information', 'That effective date already exist - select it from the drop-down before making changes', null, Ext.MessageBox.INFO);
					} else { // create new effective date
						// me.formFieldValues = me.updateDetailId(me.formFieldValues, true);
						me.getConfirmation('Do you want to create a new effective-dated row?', 'Confirm', me.formFieldValues.otRuleId);
					}
				} else { // update record
					me.save(me);
				}
			} else { // new record
				me.getConfirmation('Do you want to create a new effective-dated row?', 'Confirm', me.formFieldValues.otRuleId);
			}
		}

	},

	// Common code to display the confirmation message before submision of form
	getConfirmation : function(confirmationMsg, title, otRuleId) {
		var me = this;
		Ext.Msg.show({
			title : (title != "") ? title : 'Confirm',
			msg : confirmationMsg,
			buttons : Ext.Msg.YESNO,
			icon : Ext.Msg.QUESTION,
			fn : function(btn) {
				if (btn === 'yes') {
					// submiting the record
					if (otRuleId != '' && otRuleId != undefined) {
						me.formFieldValues = me.updateDetailId(me.formFieldValues, true);
					}
					me.save(me);
				} else {
					if (otRuleId != '' && otRuleId != undefined) {
						me.formFieldValues = me.updateDetailId(me.formFieldValues, false);
						me.save(me);
					} else {
						return;
					}
				}
			}

		});
	},
	updateDetailId : function(formValues, isNewRecordWithSameOtRuleId) {
		var otRuleHeaderDetailDtoList = formValues.otRuleHeaderDto.otRuleHeaderDetailDtoList;
		for (var i = 0; i < otRuleHeaderDetailDtoList.length; i++ ) {
			if (isNewRecordWithSameOtRuleId) {
				otRuleHeaderDetailDtoList[i].otRuleDetailId = null;
				for (var j = 0; j < otRuleHeaderDetailDtoList[i].otRuleMultiplierDetailList.length; j++ ) {
					otRuleHeaderDetailDtoList[i].otRuleMultiplierDetailList[j].ruleMultiplierDetailId = null;
				}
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
		var me = this;

		me.formFieldValues = '';
		me.otRuleId = null;
		me.currentEffectiveDate = null;
		me.lookupReference('effectiveDateList').getStore().removeAll();
		me.lookupReference('otRulesGrid').getStore().clearFilter();
		me.lookupReference('otRulesGrid').getStore().load();
		me.lookupReference('otRulesForm').reset();

		me.createInitialDetailRecord();

	},

	prepareRequestObject : function() {
		var me = this;
		me.currentForm = me.lookupReference('otRulesForm');
		me.currentGrid = me.lookupReference('otRulesGrid');
		var otRuleDetail = me.lookupReference('otRuleDetail').getValues();
		otRuleDetail.isActive = me.lookupReference('isActive').getValue() ? 1 : 0;
		otRuleDetail.isStandardRule = me.lookupReference('isStandardRule').getValue() ? 1 : 0;
		var otRuleHeader = me.lookupReference('otRuleHeaderForm').getValues();
		if (me.lookupReference('longDayRuleCombo').getValue() != null) {
			otRuleHeader.otRuleLongDayId = me.lookupReference('longDayRuleCombo').getValue();
		} else {
			otRuleHeader.otRuleLongDayId = null;
		}
		var otMultiplierDetail = me.lookupReference('otMultiplierForm').getValues();

		var otRuleHeaderDetailDtoList = me.processDetailGridObject(otMultiplierDetail);
		otRuleHeader.otRuleHeaderDetailDtoList = otRuleHeaderDetailDtoList;
		otRuleDetail.otRuleHeaderDto = otRuleHeader;
		me.formFieldValues = otRuleDetail;
		return me.formFieldValues;
	},

	processDetailGridObject : function(otMultiplierDetail) {
		var me = this;
		var otRuleHeaderForm = me.lookupReference('otRuleHeaderForm');
		var otMultiplierDetailForm = me.lookupReference('otMultiplierForm').getForm();
		// var otMultiplierDetail = me.lookupReference('otMultiplierForm');

		var otRuleDetails = otRuleHeaderForm.detailRecord;

		if (otMultiplierDetail && otRuleDetails) {
			// headerDetailObj.otRuleMultiplierDetailList = [];

			// Check if there are more than 8 records
			var maxCnt = !Ext.isEmpty(otMultiplierDetail.r13Multiplier) && otMultiplierDetail.r13Multiplier > 0 ? 13 : !Ext.isEmpty(otMultiplierDetail.r12Multiplier) && otMultiplierDetail.r12Multiplier > 0 ? 12
					: !Ext.isEmpty(otMultiplierDetail.r11Multiplier) && otMultiplierDetail.r11Multiplier > 0 ? 11 : !Ext.isEmpty(otMultiplierDetail.r10Multiplier) && otMultiplierDetail.r10Multiplier > 0 ? 10 : !Ext.isEmpty(otMultiplierDetail.r9Multiplier) && otMultiplierDetail.r9Multiplier > 0 ? 9
							: 8;

			for (var i = 0; i < otRuleDetails.length; i++ ) {

				var ruleDetail = otRuleDetails[i].data ? otRuleDetails[i].data : otRuleDetails[i];
				var dayCodeFormId = 'dayCode' + ruleDetail.dayCode + 'Form';
				var dayCodeForm = me.lookupReference(dayCodeFormId);
				var dayCodeFormData = dayCodeForm.getValues();

				// Set other values to the detail record.
				ruleDetail.goldTimeAfter = dayCodeFormData.goldTimeAfter;
				ruleDetail.isApplyOtCeiling = dayCodeFormData.isApplyOtCeiling;
				ruleDetail.isGoldTimeRound1stHour = dayCodeFormData.isGoldTimeRound1stHour;
				ruleDetail.isTravelMinCall = dayCodeFormData.isTravelMinCall;
				ruleDetail.otPremium = dayCodeFormData.otPremium;
				ruleDetail.shortWorkProrationPercent = dayCodeFormData.shortWorkProrationPercent;
				ruleDetail.travelMaxMultiplier = dayCodeFormData.travelMaxMultiplier;
				ruleDetail.travelMinMultiplier = dayCodeFormData.travelMinMultiplier;
				ruleDetail.isTravelOutsideMcCountsToGold = dayCodeFormData.isTravelOutsideMcCountsToGold;

				var multiplierList = ruleDetail.otRuleMultiplierDetailList;

				for (var m = 0; m < multiplierList.length; m++ ) {
					var multiplierObj = multiplierList[m].data ? multiplierList[m].data : multiplierList[m];
					var idx = m + 1;
					if (me.lookupReference('splitWeeklyOt').getValue() && idx > 1 && idx <= 3) {
						var rMultiplierId = 'r' + idx + 'MultiplierDup';
						var rMultiplier = otMultiplierDetailForm.findField(rMultiplierId);
					} else {
						var rMultiplierId = 'r' + idx + 'Multiplier';
						var rMultiplier = otMultiplierDetailForm.findField(rMultiplierId);
					}


					var rHoursId = 'r' + idx + 'Hours';
					var rHours = dayCodeForm.getForm().findField(rHoursId);

					multiplierObj.ruleMultiplier = rMultiplier && rMultiplier.getValue() ? rMultiplier.getValue() : multiplierObj.ruleMultiplier;
					multiplierObj.ruleHours = rHours && rHours.getValue() != undefined ? rHours.getValue() : multiplierObj.ruleHours;
				}

				// Add new multipliers
				if (maxCnt > multiplierList.length) {
					var newMultiplierCount = maxCnt - multiplierList.length;

					for (var cnt = multiplierList.length + 1; cnt <= maxCnt; cnt++ ) {
						var rMultiplierId = 'r' + cnt + 'Multiplier';
						var rMultiplier = otMultiplierDetailForm.findField(rMultiplierId);

						var rHoursId = 'r' + cnt + 'Hours';
						var rHours = dayCodeForm.getForm().findField(rHoursId);

						var newMultiplier = {
							// otRuleDetailId: ruleDetail.otRuleDetailId,
							ruleMultiplierDetailId : 0,
							ruleMultiplier : rMultiplier.getValue(),
							ruleHours : rHours.getValue(),
							ruleSortIndex : cnt
						};

						multiplierList.push(newMultiplier);
					}
				}
			}
		}

		return otRuleDetails;
	},

	/* function to provide the duplicate functionality */
	onDuplicateBtnClick : function(btn) {
		var me = this;
		// prepare request object
		me.formFieldValues = me.prepareRequestObject();
		// get the form values
		var copyRuleName = me.lookupReference('ruleNameField').getValue() + " - Copy";
		me.formFieldValues.ruleName = copyRuleName;
		me.formFieldValues.otRuleId = null;
		me.formFieldValues.otRuleHeaderDto.otRuleHeaderId = null;
		me.formFieldValues.otRuleHeaderDto.otRuleId = null;
		var otRuleDetailDtoList = me.formFieldValues.otRuleHeaderDto.otRuleHeaderDetailDtoList;
		// if (me.otRuleDetailId != null) {
		for (var i = 0; i < otRuleDetailDtoList.length; i++ ) {
			otRuleDetailDtoList[i].otRuleDetailId = null;
			otRuleDetailDtoList[i].otRuleHeaderId = null;
			for (var j = 0; j < otRuleDetailDtoList[i].otRuleMultiplierDetailList.length; j++ ) {
				otRuleDetailDtoList[i].otRuleMultiplierDetailList[j].ruleMultiplierDetailId = null;
			}
		}
		// }
		// code to copy record
		me.showConfirmation('Confirm that you want to copy this row to "' + copyRuleName + '"?', 'Confirm', Helper.COPY_OPERATION, me.lookupReference('otRulesGrid'), me.lookupReference('otRulesForm').getForm(), me.formFieldValues);
	},

	// Common code to display the confirmation message before submision of form
	showConfirmation : function(confirmationMsg, title, operation, currentGrid, currentForm, formFieldValues, isGridListRefresh) {
		var me = this;
		Ext.Msg.show({
			title : (title != "") ? title : 'Confirm',
			msg : (confirmationMsg != "") ? confirmationMsg : 'Are you sure you want to delete this row?',
			buttons : Ext.Msg.YESNO,
			icon : Ext.Msg.QUESTION,
			fn : function(btn) {
				if (btn === 'yes') {
					// Showing the progress bar
					me.showProgressWindow('Updating, please wait...', 'Updating...');
					// submiting the record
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
		var me = this;
		me.formFieldValues = '';
		me.otRuleId = null;
		me.currentEffectiveDate = null;
		// Searching the delete button
		var deleteBtn = Ext.ComponentQuery.query('button[text="Delete"]', me.lookupReference('otRulesForm'))[0];
		// Searching the duplicate button
		var duplicateBtn = Ext.ComponentQuery.query('button[text="Duplicate"]', me.lookupReference('otRulesForm'))[0];

		if (deleteBtn) {
			// enabling delete button
			deleteBtn.setDisabled(true);
		}
		if (duplicateBtn) {
			// enabling duplicate button
			duplicateBtn.setDisabled(true);
		}
		me.lookupReference('effectiveDateList').getStore().removeAll();
		me.lookupReference('otRulesForm').reset();

		me.createInitialDetailRecord();
	},

	isValidContent : function() {
		var me = this;
		if (parseFloat(me.lookupReference('weekOtAfterField').getValue()) < 24) {
			Helper.showMessage('Error', 'Weekly total hours must be greater than 24', null, Ext.MessageBox.ERROR);
			me.lookupReference('weekOtAfterField').focus();
			return false;
		}
		if ((parseFloat(me.lookupReference('default100xField').getValue()) > 0) || (parseFloat(me.lookupReference('default150xField').getValue()) > 0) || (parseFloat(me.lookupReference('default200xField').getValue()) > 0)) {
			if ((parseFloat(me.lookupReference('default100xField').getValue()) != 99) && (parseFloat(me.lookupReference('default150xField').getValue()) != 99) && (parseFloat(me.lookupReference('default200xField').getValue()) != 99)) {
				Helper.showMessage('Error', 'If Defaults specified, one entry must have 99', null, Ext.MessageBox.ERROR);
				me.lookupReference('default100xField').focus();
				return false;
			}
		} else {
			if (parseFloat(me.lookupReference('r1Multiplier').getValue()) == 0) {
				Helper.showMessage('Error', 'When Day 1-5 1X Value is Zero, Defaults must be entered.', null, Ext.MessageBox.ERROR);
				me.lookupReference('default100xField').focus();
				return false;
			}
		}

		return true;
	},

	isSplitWeeklyOtChanged : function(checkbox, newValue, oldValue, eOpts) {
		var me = this;

		if (newValue) {
			me.lookupReference('r2Multiplier').hide();
			me.lookupReference('r3Multiplier').hide();
			me.lookupReference('r2MultiplierDup').show();
			me.lookupReference('r3MultiplierDup').show();
		} else {
			me.lookupReference('r2Multiplier').show();
			me.lookupReference('r3Multiplier').show();
			me.lookupReference('r2MultiplierDup').hide();
			me.lookupReference('r3MultiplierDup').hide();
		}
	}
});
