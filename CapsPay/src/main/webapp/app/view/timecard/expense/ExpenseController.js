/**
 * Timecard Expense view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.timecard.expense.ExpenseController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.timecard-expense-viewctrl',
	mixins : ['CapsPay.util.CommonToolbarFunction'],
	// requires : ['CapsPay.view.adminview.rules.fringerulelines.FringeVendorSearchWindow'],
	crewTimecardController : null,
	timecardHeaderId : null,
	contractId : null,
	defaultExpenseDate : null,
	batchStatus : null,
	employeeGross : null,
	isOneDaySag : null,
	isNegativeTimeCard : false,
	setDefaultTrackingKeyValues : null,
	isClientProdJobNumSetupExists : 0,
	workDates:[],
	saveDateValue:0,
	negativeQuantityValue:null,
	paidDates : [],
	eorEmployeeId : null,
	isOtherDateUpdate:null,
	prevOtherDateField:null,
	kitRentalDates :[],
	onExpenseViewRender : function() {
		var me = this;
		if (!Helper.isInternalUser() || me.isClientProdJobNumSetupExists != 1) {
			me.lookupReference('clientProdjobNumberCombo').hide();
			me.lookupReference('timecardExpenseGrid').columns[9].hide();
			me.lookupReference('timecardExpenseGrid').columnManager.headerCt.enableColumnHide = false;
		} else {
			me.lookupReference('clientProdjobNumberCombo').show();
			var clientProdJobNumberStore = me.getStore('clientProdJobNumberComboList');
			clientProdJobNumberStore.getProxy().setExtraParams({
				'clientId' : Helper.getClientId(),
				'projectId' : Helper.getProjectId(),
				'batchId' : Helper.getBatchId()
			});
			clientProdJobNumberStore.load();
		}
		Helper.setTrackingKeys(me);
		// load location combo
		me.loadWorkLocations();
		// load expense combo
		me.loadExpenseDefinitions();
		me.lookupReference('deleteButton').disable();
		me.createDynamicTabIndexes();
		me.lookupReference('documentIdButton').hide();
	},
	hasNonSpace: function (s) {
		return typeof s === 'string' && /\S/.test(s);
	},
	onExpenseRecordSelect: function (view, selectedRecord, item, index, event) {
		var me = this;
		me.negativeQuantityValue = null;
		var isFinalized = Helper.getInvoiceGroupFinalizeStatusByBatchId(Helper.getBatchId());
		if (selectedRecord != undefined) {
			if (selectedRecord.getData().isActive == 1) {
				me.lookupReference('expenseReadOnlyCombo').hide();
				me.lookupReference('expenseCombo').show();
			} else {
				me.lookupReference('expenseCombo').hide();
				me.lookupReference('expenseReadOnlyCombo').show();
				me.lookupReference('expenseReadOnlyCombo').setValue(selectedRecord.getData().expenseName);
			}

			me.lookupReference('timecardExpenseForm').loadRecord(selectedRecord);

			if (me.crewTimecardController.isOpen(me.batchStatus) && Permission.isUserAuthorized("PcWorkBatch", null)) {
				me.lookupReference('deleteButton').enable();
			}

			if (Helper.isInternalUser() && (Permission.getIsMasterAdmin() || Permission.isUserAuthorized('CcEditSaveCostCodes_RW', null))) {
				if (me.lookupReference('saveButton').disabled && isFinalized == 1) {
					me.lookupReference('saveCCButton').enable();
				}
			}

			var documentIdValue = selectedRecord.getData().documentId;

			if (this.hasNonSpace(documentIdValue)) {
				me.lookupReference('documentIdButton').show();
			} else {
				me.lookupReference('documentIdButton').hide();
			}

			if (Helper.getEorId() != null && Helper.getEorId() == 1) {
				me.negativeQuantityValue = selectedRecord.data.expenseQuantity < 0 ? selectedRecord.data.expenseQuantity : null;
				// Load workDates checkboxes and base UI
				me.loadWorkDates(selectedRecord.getData().expenseCode);
				// Restore rentalDays (work dates or other dates)
				if (selectedRecord.get('rentalDays') && selectedRecord.data.expenseCode== 'KITN'
					&& Helper.getTimecardType() != null	&& Helper.getTimecardType() == 'CREW') {
					me.kitRentalDates = selectedRecord.get('rentalDays');
					var rentalDays = selectedRecord.get('rentalDays');
					if (rentalDays && typeof rentalDays === 'string') {
						try {
							rentalDays = rentalDays.replace(/["\[\]]/g, '');
							var rentalDates = rentalDays.split(',').filter(Boolean);

							// Normalize all rentalDates to dd/mm/yyyy format first
							var normalizedRentalDates = [];
							for (var r = 0; r < rentalDates.length; r++) {
								var rawDate = rentalDates[r];
								var parsedDate = null;

								// Parsing in known date formats
								var formatsToTry = [
									'm/d/y', 'Y-m-d', 'm-d-Y', 'd/m/Y', 'Y/m/d', 'd-m-Y', 'm-d-y' // <-- Added this
								];
								for (var f = 0; f < formatsToTry.length && !parsedDate; f++) {
									parsedDate = Ext.Date.parse(rawDate, formatsToTry[f]);
								}
								if (parsedDate) {
									var formatted = Ext.Date.format(parsedDate, 'm/d/y');
									normalizedRentalDates.push(formatted);
								}
							}

							// Try to match and select in Work Date checkboxes
							for (var i = 0; i < 7; i++) {
								var checkboxRef = me.lookupReference('date' + i + 'Name');
								if (checkboxRef) {
									var label = checkboxRef.getFieldLabel();
									var foundIndex = normalizedRentalDates.indexOf(label);

									if (foundIndex !== -1) {
										checkboxRef.setValue(true);
										normalizedRentalDates.splice(foundIndex, 1); // Remove matched label
									}
								}
							}

							if (normalizedRentalDates.length > 0) {
								var otherDateField = me.lookupReference('otherDateField');
								var saturdayRentalDates = [];
								var parsedDates = [];

								// Parse all rentalDates and look for Saturdays
								normalizedRentalDates.forEach(function(dateStr) {
									var parsed = Ext.Date.parse(dateStr, 'm/d/y');
									if (parsed) {
										parsedDates.push({ original: dateStr, parsed: parsed });
										if (parsed.getDay() === 6) {
											saturdayRentalDates.push(parsed);
										}
									}
								});

								var useDate = null;
								if (saturdayRentalDates.length > 0) {
									// Saturday exists directly in rentalDates
									useDate = saturdayRentalDates[0];
								} else if (parsedDates.length > 0) {
									// Calculate the Saturday of the week for the first rentalDate
									var firstDate = parsedDates[0].parsed;
									var dayOffset = 6 - firstDate.getDay(); // Days until Saturday
									useDate = Ext.Date.add(firstDate, Ext.Date.DAY, dayOffset);
								}

								if (useDate && otherDateField) {
									me.isOtherDateUpdate = 1;
									me.prevOtherDateField = useDate;
									otherDateField.setValue(useDate);
									me.onOtherDateFieldChange(otherDateField, useDate);

									// Now select checkboxes that match rentalDates
									var otherDatesFieldSet = me.lookupReference('otherDatesFieldSet');
									if (otherDatesFieldSet) {
										me.paidDatesCheck(otherDatesFieldSet,1);
										var allCheckBoxes = otherDatesFieldSet.query('checkbox');
										var selectedCount = 0;

										for (var j = 0; j < allCheckBoxes.length; j++) {
											var cb = allCheckBoxes[j];
											if (normalizedRentalDates.indexOf(cb.getFieldLabel()) !== -1) {
												cb.setValue(true);
												selectedCount++;
											}
										}

										var qtyField = me.lookupReference('expenseQuantityField');
										if (qtyField) {
											qtyField.setValue(me.negativeQuantityValue == null ? selectedCount : me.negativeQuantityValue);
											qtyField.setReadOnly(true);
										}
									}
								}
							}
							me.getKitRentalDatesForEmployee();
						} catch (e) {
							console.error('Invalid rentalDays:', rentalDays);
						}
					}
				}
			}
		}
	},

	loadWorkLocations : function() {
		var me = this;
		var workLocationStore = me.getStore('loactionComboList');
		workLocationStore.getProxy().setExtraParams({
			'projectId' : Helper.getProjectId(),
			'isExternalUser' : (Helper.isClientUser() || Helper.isExternalUser()) ? 1 : 0
		// that is based upon external user
		});
		workLocationStore.load(function(records, operation, success) {
			if (success) {
				var workLocationCombo = me.lookupReference('locationCombo');
				if (workLocationStore.getCount() == 1) {
					var selectedRecord = workLocationStore.getAt(0);
					workLocationCombo.select(selectedRecord);
					workLocationCombo.fireEvent('select', workLocationCombo, selectedRecord);
				} else {
					// set default value of location combo
					var projectLocationId = null;
					if (me.isOneDaySag == null) {
						projectLocationId = me.crewTimecardController.lookupReference('workLocationCombo').getValue();
					} else {
						projectLocationId = me.crewTimecardController.sagTimecardData.projectLocationId;
					}

					if (projectLocationId != null) {
						workLocationCombo.setValue(projectLocationId);
					}
				}
			}
		});
	},

	loadExpenseDefinitions : function() {
		var me = this;
		var expenseComboStore = me.getStore('expenseComboList');
		expenseComboStore.getProxy().setExtraParams({
			'isOtherExpenseOnly' : 0
		});
		expenseComboStore.load(function(records, operation, success) {
			if (expenseComboStore.getCount() > 0 && success) {
				var selectedRecord = expenseComboStore.getAt(0);
				var expenseCombo = me.lookupReference('expenseCombo');
				expenseCombo.select(selectedRecord);
				expenseCombo.fireEvent('select', expenseCombo, selectedRecord);
			}
		});
	},

	onExpenseSelect : function(combo, record) {
		var me = this;
		me.getContractExpenseScaleRate();
		if (record.get('isShowLocation') == 1) {
			me.lookupReference('expenseLocationField').show();
			if (me.lookupReference('locationCombo').getSelectedRecord())
				me.lookupReference('expenseLocationField').setValue(me.lookupReference('locationCombo').getSelectedRecord().get('locationName'));
		} else {
			me.lookupReference('expenseLocationField').hide();
		}
		if (Helper.getEorId() != null && Helper.getEorId() == 1) {
			me.loadWorkDates(record.getData().expenseCode);
		}
	},

	/*
	 * onExpenseRateEnter : function(field, e) { var me = this; if (e.getKey() == e.ENTER || e.getKey() == e.TAB) { me.computeTotal(); } }, // Compute total. computeTotal : function() { var me = this; var expenseQuantity = parseFloat(me.lookupReference('expenseQuantityField').getValue()); var
	 * expenseRate = parseFloat(me.lookupReference('expenseRateField').getValue()); var expenseTaxable = parseFloat(me.lookupReference('expenseTaxableField').getValue()); if(expenseQuantity > 0 && expenseRate > 0 && expenseTaxable <= 0) { //entered qty and rate, not total, so calc total var
	 * expenseTaxable = expenseQuantity*expenseRate*100.000; me.lookupReference('expenseTaxableField').setValue(expenseTaxable/100); } },
	 */

	onCalculateAmount : function() {
		var me = this;
		var txtQuantity = me.lookupReference('expenseQuantityField').getValue();
		var txtRate = me.lookupReference('expenseRateField').getValue();
		var total = txtQuantity * txtRate;
		me.lookupReference('expenseTaxableField').setValue(total);
	},

	getContractExpenseScaleRate : function() {
		var me = this;
		var params = {
			'expenseDefinitionId' : me.lookupReference('expenseCombo').getValue(),
			'contractId' : me.contractId
		};

		Ext.Ajax.setTimeout(360000);
		Ext.Ajax.request({
			url : 'expenseController/getContractExpenseScaleRate',
			timeout : 360000, // 120 seconds
			method : 'GET',
			params : params,
			// jsonData : formValues,
			success : function(response) {
				try {
					if (response.responseText != '') {
						var result = Ext.decode(response.responseText);
						me.lookupReference('expenseRateField').setValue(result);
					}
				} catch (ex) {
					// Hide the progress bar upon success of operation
					Ext.MessageBox.hide();
					Ext.Msg.alert('Status', 'Exception: ' + ex.Message);

				}
			},
			failure : function(response) {
				if (response.responseText) {
					Ext.Msg.alert('Error', response.responseText);
				} else {
					//Ext.Msg.alert('Whoops', 'Something wrong happened!');
				}
			}
		});
	},

	onClearBtnClick : function(btn) {
		var me = this;
		me.resetToDefaults();
	},

	resetToDefaults : function() {
		var me = this;
		var expenseForm = me.lookupReference('timecardExpenseForm');

		// Manually clear dynamic Other Date controls BEFORE form reset
		var otherDateField = me.lookupReference('otherDateField');
		if (otherDateField) {
			otherDateField.suspendEvents(false); // suspend to avoid firing change listeners
			otherDateField.setValue(null);
			otherDateField.disable(); // optional
			otherDateField.resumeEvents();
		}
		var otherDatesFieldSet = me.lookupReference('otherDatesFieldSet');
		if (otherDatesFieldSet) {
			otherDatesFieldSet.removeAll();
		}
		// Clear all Work Date checkboxes before resetting
		me.resetWorkDateCheckboxes();
		if (expenseForm) {
			expenseForm.reset();
		}
		// set default value of location combo
		if (me.crewTimecardController.lookupReference('workLocationCombo')) {
			var projectLocationId = me.crewTimecardController.lookupReference('workLocationCombo').getValue();
			if (projectLocationId != null) {
				me.lookupReference('locationCombo').setValue(projectLocationId);
			}
		}
		if (me.isOneDaySag == 1) {
			me.lookupReference('locationCombo').setValue(me.crewTimecardController.sagTimecardData.projectLocationId);
		}
		// set default expense date
		me.lookupReference('expenseDateField').setValue(me.defaultExpenseDate);

		if (Helper.getClientType() != 'COMMERCIAL' && me.setDefaultTrackingKeyValues) {
			me.lookupReference('tk1Name').setValue(me.setDefaultTrackingKeyValues.tk1Name);
			me.lookupReference('tk2Name').setValue(me.setDefaultTrackingKeyValues.tk2Name);
			me.lookupReference('tk3Name').setValue(me.setDefaultTrackingKeyValues.tk3Name);
			me.lookupReference('tk4Name').setValue(me.setDefaultTrackingKeyValues.tk4Name);
			me.lookupReference('tk5Name').setValue(me.setDefaultTrackingKeyValues.tk5Name);
			me.lookupReference('tk6Name').setValue(me.setDefaultTrackingKeyValues.tk6Name);
			me.lookupReference('tk7Name').setValue(me.setDefaultTrackingKeyValues.tk7Name);
			me.lookupReference('tk8Name').setValue(me.setDefaultTrackingKeyValues.tk8Name);
			me.lookupReference('tk9Name').setValue(me.setDefaultTrackingKeyValues.tk9Name);
			me.lookupReference('tk10Name').setValue(me.setDefaultTrackingKeyValues.tk10Name);
		}

		if (me.crewTimecardController.isOpen(me.batchStatus) && Permission.isUserAuthorized("PcWorkBatch", null)) {
			me.lookupReference('saveButton').enable();
			me.lookupReference('deleteButton').enable();
		} else {
			me.lookupReference('saveButton').disable();
			me.lookupReference('deleteButton').disable();
		}
		if (me.isNegativeTimeCard == true) {
			me.lookupReference('saveButton').disable();
			me.lookupReference('deleteButton').disable();
		}
		me.lookupReference('expenseReadOnlyCombo').hide();
		me.lookupReference('expenseCombo').show();
		if(me.lookupReference('saveButton').disabled){
			me.lookupReference('saveCCButton').enable();
		}
		me.lookupReference('expenseDateField').show();
		me.lookupReference('expenseQuantityField').enable();
	},

	onSaveBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('timecardExpenseForm');
		me.currentGrid = me.lookupReference('timecardExpenseGrid');
		var formFieldValues = me.currentForm.getValues();
		formFieldValues.deleted = 0;
		var selectedExpense = me.lookupReference('expenseCombo').getSelectedRecord();
		formFieldValues.workDates=[];
		if (Helper.getEorId() != null && Helper.getEorId() == 1 && Helper.getTimecardType() != null
			&& Helper.getTimecardType() == 'CREW' && selectedExpense.data.expenseCode== 'KITN') {
            // Collect selected Work Date checkboxes
            for (var i = 0; i < me.workDates.length; i++) {
                var workDateCheckbox = me.lookupReference('date' + i + 'Name');
                if (workDateCheckbox && workDateCheckbox.getValue()) {
                    formFieldValues.workDates.push(workDateCheckbox.getFieldLabel());
                }
            }
			var otherDateRawValue = me.lookupReference('otherDateField').getRawValue();
			if (otherDateRawValue) {
				// Collect selected Other Date checkboxes
				for (var j = 0; j < 7; j++) {
					var otherDateCheckbox = me.lookupReference('otherDateCheckbox' + j);
					if (otherDateCheckbox && otherDateCheckbox.getValue()) {
						formFieldValues.workDates.push(otherDateCheckbox.getFieldLabel());
					}
				}
				if (formFieldValues.workDates.length != 0 && me.paidDates != null && me.paidDates.length != 0) {
					for (var j = 0; j < formFieldValues.workDates.length; j++) {
						var cbDate = formFieldValues.workDates[j];
						var isSaveApiDate = Ext.Array.some(me.paidDates, function (apiDate) {
							var formattedApiDate = Ext.Date.format(new Date(apiDate), 'm/d/y');
							return formattedApiDate === cbDate;
						});
						if (!isSaveApiDate) {
							Helper.showMessage('Error', "Employee has no wages for the selected dates/week.", null, Ext.MessageBox.ERROR);
							return;
						}
					}
				} else if (formFieldValues.workDates.length != 0 && me.paidDates != null && me.paidDates.length == 0) {
					Helper.showMessage('Error', "Employee has no wages for the selected dates/week.", null, Ext.MessageBox.ERROR);
					return;
				} else if (formFieldValues.workDates.length === 0 && me.paidDates != null && me.paidDates.length != 0) {
					Helper.showMessage('Error', "Employee has no wages for the selected dates/week.", null, Ext.MessageBox.ERROR);
					return;
				}
			}

			if (formFieldValues.workDates.length != 0) {
				var formattedRentalDates = Ext.Array.map(me.existingRentalDates, function (apiDate) {
					var parsed = Ext.Date.parse(apiDate, "Y-m-d");
					return Ext.Date.format(parsed, "m/d/y");
				});

                var kitRentalDates = (formFieldValues.timecardExpenseId != null && formFieldValues.timecardExpenseId != "") ? me.kitRentalDates : [];
				if (Ext.isString(kitRentalDates)) {
					try {
						kitRentalDates = Ext.decode(kitRentalDates);
					} catch (e) {
						kitRentalDates = []; // fallback safe
					}
				}
				var formattedExistingDates = Ext.Array.map(kitRentalDates || [], function (d) {
					var parsed = Ext.Date.parse(d, "Y-m-d");  // me.kitRentalDates should be "Y-m-d"
					return Ext.Date.format(parsed, "m/d/y");
				});

				var effectiveRentalDates = Ext.Array.filter(formattedRentalDates, function (d) {
					return !Ext.Array.contains(formattedExistingDates, d);
				});

				var matchedDates = Ext.Array.filter(formFieldValues.workDates, function (workDate) {
					return Ext.Array.contains(effectiveRentalDates, workDate);
				});

				if (matchedDates.length > 0) {
					Helper.showMessage('Error', "The following dates are already used in another Kit Rental expense row: " + matchedDates.join(", "), null, Ext.MessageBox.ERROR);
					return;
				}
				var lastSelectedDate = formFieldValues.workDates[formFieldValues.workDates.length-1];
				var parsedDate = Ext.Date.parse(lastSelectedDate, "m/d/y");
				var formattedDate = Ext.Date.format(parsedDate, "Y-m-d");
				formFieldValues.expenseDate = formattedDate;
			}
			// Convert selected dates to comma-separated string
			var expenseDays = '';
			for (var k = 0; k < formFieldValues.workDates.length; k++) {
				expenseDays += formFieldValues.workDates[k] + ',';
			}
			formFieldValues.rentalDays = expenseDays;

			// Calculate amount
			var txtQuantity = me.lookupReference('expenseQuantityField').getValue();
			var txtRate = me.lookupReference('expenseRateField').getValue();
			var total = txtQuantity * txtRate;
			me.lookupReference('expenseTaxableField').setValue(total);

			formFieldValues.expenseRate= txtRate;
			formFieldValues.expenseTaxable= total;
			formFieldValues.expenseQuantity= txtQuantity;
			me.saveDateValue = 1;
		}
		if (me.currentForm != null) { // TODO : Change it
			if (!me.currentForm.isValid()) {
				Helper.showMessage('Warning', "Changes will not be saved until all the required fields are completed!", null, Ext.MessageBox.ALERT);
				return;
			}
		}
		if (selectedExpense == null) {
			Ext.Msg.show({
				title : 'Error',
				msg : 'You can not update this expense, because it is inactive',
				icon : Ext.Msg.INFO,
				buttons : Ext.Msg.OK 
			});
			return;
		}	
		formFieldValues.expenseName = selectedExpense.getData().expenseName;
		formFieldValues.timecardHeaderId = me.timecardHeaderId;
		formFieldValues.batchId = Helper.getBatchId();
		formFieldValues.projectId = Helper.getProjectId();

		if (me.isOneDaySag != 1) {
			formFieldValues.eorEmployeeId = me.crewTimecardController.crewTimecardData.eorEmployeeId;
		} else {
			formFieldValues.eorEmployeeId = me.crewTimecardController.sagTimecardData.eorEmployeeId;
		}
		if (me.lookupReference('locationCombo').getSelectedRecord()) {
			formFieldValues.locationId = me.lookupReference('locationCombo').getSelectedRecord().get('locationId');
			if (me.lookupReference('locationCombo').getSelectedRecord().get('locationCode') == "HS - HS" && me.isOneDaySag != 1) {
				formFieldValues.isHomeState = 1;
			} else {
				formFieldValues.isHomeState = 0;
			}
		}
		var trackingKeyData = Helper.getCurrentTrackingKeyData();
		if (trackingKeyData.tk1Allow == 1) {
			formFieldValues.tk1Allow = 1;
		} else {
			formFieldValues.tk1Allow = 0;
		}

		if (selectedExpense) {
			formFieldValues.expenseCode = selectedExpense.getData().expenseCode;
		}
		var regExp1 = null;
		if (Helper.getCurrentProjectData().isAllowSpecialCharacterTKValues == 0 && Helper.getCurrentClientData().isAllowSpecialCharacterTKValues == 0) {
			regExp1 = /^[a-zA-Z0-9]*$/;
		} else {
			regExp1 = /^[-a-zA-Z0-9._]*$/;
		}
		if (me.currentForm.isValid() && me.isValidContent()) {
			me.lookupReference('deleteButton').disable();
			formFieldValues = Helper.prefixTrackingKeySet(formFieldValues);
			if (Helper.getClientType() == 'COMMERCIAL' && me.isOneDaySag != 1) {
				if (!regExp1.test(formFieldValues.tk1Value)) {
					isValid = false;
					Helper.showMessage('Error', "Please Enter Valid #AICP Number" , null, Ext.MessageBox.ERROR);
					return;
				}
			}
			if (formFieldValues.timecardHeaderId == null || formFieldValues.timecardHeaderId == 0) {
				var timecardExpense = Ext.create('CapsPay.model.timecard.Expense');
				Ext.apply(timecardExpense.data, formFieldValues);
				var expenseStore = me.lookupReference('timecardExpenseGrid').getStore();

				if (formFieldValues.updateCount == "") {
					timecardExpense.set('timecardExpenseId', 0);
					delete timecardExpense.data.id;
					expenseStore.add(timecardExpense.data);
					delete timecardExpense.data.id;
					me.crewTimecardController.expenseList.push(timecardExpense.data);
				} else {
					var selectedIndex = me.lookupReference('timecardExpenseGrid').getSelectionModel().selectionStartIdx;
					expenseStore.removeAt(selectedIndex);
					delete timecardExpense.data.id;
					timecardExpense.set('timecardExpenseId', 0);
					expenseStore.add(timecardExpense.data);
					delete timecardExpense.data.id;
					me.crewTimecardController.expenseList.splice(selectedIndex, 1);
					me.crewTimecardController.expenseList.push(timecardExpense.data);
				}
				me.calculateBeforeCompute();
				me.onClearBtnClick();
			} else {
				if (selectedExpense.getData().isFringeable == 1) {
					Ext.Msg.show({
						title : 'Warning',
						msg : 'You must Recalculate Fringes if Pensionable reimbursements added.',
						buttons : Ext.Msg.OK,
						fn : function(btn) {
							if (btn === 'ok') {
								me.saveOrUpdateExpense(formFieldValues, me.currentGrid, me.currentForm);
							} else {
								return;
							}
						}
					});
				} else{
					me.saveOrUpdateExpense(formFieldValues, me.currentGrid, me.currentForm);
				}
			}
		}
	},
	
	saveOrUpdateExpense : function(formFieldValues, currentGrid, currentForm) {
		var me = this;
		me.kitRentalDates = [];
		if (formFieldValues.updateCount == undefined || formFieldValues.updateCount == "") {
			formFieldValues.updateCount = 0;
		}
		if (formFieldValues.timecardExpenseId != null && formFieldValues.timecardExpenseId != 0) { // update the record
			me.showProgressWindow('Updating, please wait...', 'Updating...');
			me.submitFormDetails(Helper.CREATE_OPERATION, currentGrid, currentForm, formFieldValues);
		} else { // new record saving
			me.showProgressWindow('Saving, please wait...', 'Saving...');
			me.submitFormDetails(Helper.CREATE_OPERATION, currentGrid, currentForm, formFieldValues);
		}
	},

	onDeleteBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('timecardExpenseForm');
		me.currentGrid = me.lookupReference('timecardExpenseGrid');
		var selectedRecord = me.currentGrid.getSelectionModel().getSelection()[0].data;
		selectedRecord.deleted = 1;
		selectedRecord.updateDatetime = null;
		delete selectedRecord.id;
		Ext.Msg.show({
			title : 'Confirm',
			msg : 'Are you sure you want to delete this row?',
			buttons : Ext.Msg.YESNO,
			icon : Ext.Msg.QUESTION,
			fn : function(btn) {
				if (btn === 'yes') {
					if (selectedRecord.timecardExpenseId == 0) {
						var expenseStore = me.lookupReference('timecardExpenseGrid').getStore();
						var selectedIndex = me.lookupReference('timecardExpenseGrid').getSelectionModel().selectionStartIdx;
						expenseStore.removeAt(selectedIndex);
						me.crewTimecardController.expenseList.splice(selectedIndex, 1);
						me.calculateBeforeCompute();
						me.onClearBtnClick();
					} else {
						// Showing the progress bar
						me.showProgressWindow('Updating, please wait...', 'Updating...');
						// submiting the record
						me.submitFormDetails(Helper.DELETE_OPERATION, me.currentGrid, me.currentForm, selectedRecord);
					}
				} else {
					return;
				}
			}
		});
	},

	calculateBeforeCompute : function() {
		var me = this;
		var totalAmount = 0;
		for (var i = 0; i < me.crewTimecardController.expenseList.length; i++ ) {
			totalAmount += me.crewTimecardController.expenseList[i].expenseTaxable;
		}
		if (me.isOneDaySag == null) {
			me.crewTimecardController.lookupReference('employeeGrossField').setValue(totalAmount);
		}
	},

	isValidContent : function() {
		var me = this;
		if (parseFloat(me.lookupReference('expenseTaxableField').getValue()) > 0 && parseFloat(me.lookupReference('expenseQuantityField').getValue()) > 0 && parseFloat(me.lookupReference('expenseRateField').getValue()) <= 0) {
			// entered total and qty, not rate, so calc rate
			var rate = parseInt(parseFloat(me.lookupReference('expenseTaxableField').getValue()) / parseFloat(me.lookupReference('expenseQuantityField').getValue()) * 100.0000 + 0.5001);
			rate = rate / 100;
			me.lookupReference('expenseRateField').setValue(rate);
		}
		/*
		 * if(parseFloat(me.lookupReference('expenseQuantityField').getValue()) > 0 && parseFloat(me.lookupReference('expenseRateField').getValue()) > 0 && parseFloat(me.lookupReference('expenseTaxableField').getValue()) <= 0) { //if entered qty and rate, not total, calc total me.computeTotal(); }
		 */
		if (parseFloat(me.lookupReference('expenseQuantityField').getValue()) <= 0) {
			Helper.showMessage("Error", "Quantity is required", me.getView(), Ext.MessageBox.ERROR);
			me.lookupReference('expenseQuantityField').focus();
			return false;
		}
		if (parseFloat(me.lookupReference('expenseRateField').getValue()) <= 0 && parseFloat(me.lookupReference('expenseTaxableField').getValue()) <= 0) {
			Helper.showMessage("Error", "Expense Rate or Amount is required", me.getView(), Ext.MessageBox.ERROR);
			me.lookupReference('expenseRateField').focus();
			return false;
		}

		/*
		 * if(parseFloat(me.lookupReference('expenseQuantityField').getValue()) > 0 && parseFloat(me.lookupReference('expenseRateField').getValue()) > 0 && parseFloat(me.lookupReference('expenseTaxableField').getValue()) > 0) { //entered rate, qty, and total - check they make sense var amount1 =
		 * parseInt(parseFloat(me.lookupReference('expenseTaxableField').getValue())*100.0000 + 0.5001); var amount2 = parseInt(parseFloat(me.lookupReference('expenseQuantityField').getValue()) * parseFloat(me.lookupReference('expenseRateField').getValue()) *100.0000 + 0.5001);
		 * 
		 * if(amount1 != amount2) { var result = amount1/100; Helper.showMessage("Error", "Amount (" + result + ") does not equal Quantity * Rate", me.getView(), Ext.MessageBox.ERROR); me.lookupReference('expenseTaxableField').focus(); return false; } }
		 */

		if (parseFloat(me.lookupReference('expenseTaxableField').getValue()) <= 0) {
			Helper.showMessage("Error", "Expense Amount is required", me.getView(), Ext.MessageBox.ERROR);
			me.lookupReference('expenseTaxableField').focus();
			return false;
		}

		if (me.lookupReference('expenseCombo').getSelectedRecord() != undefined && Ext.isEmpty(me.lookupReference('expenseLocationField').getValue())) {
			var isShowLocation = me.lookupReference('expenseCombo').getSelectedRecord().get('isShowLocation');
			if (isShowLocation == 1 && Ext.isEmpty(me.lookupReference('expenseLocationField').getValue())) {
				Helper.showMessage("Error", "Expense Location is required", me.getView(), Ext.MessageBox.ERROR);
				me.lookupReference('expenseLocationField').focus();
				return false;
			}
		}
		var trackingKeydData = Helper.getCurrentTrackingKeyData();
		if (trackingKeydData != undefined) {
			if (trackingKeydData.tk1Allow == 1 && trackingKeydData.tk1Req == 1 && Ext.isEmpty(me.lookupReference('tk1Name').getValue())) {
				Helper.showMessage("Error", trackingKeydData.tk1Name + " is required", me.getView(), Ext.MessageBox.ERROR);
				me.lookupReference('tk1Name').focus();
				return false;
			}
			if (trackingKeydData.tk2Allow == 1 && trackingKeydData.tk2Req == 1 && Ext.isEmpty(me.lookupReference('tk2Name').getValue())) {
				Helper.showMessage("Error", trackingKeydData.tk2Name + " is required", me.getView(), Ext.MessageBox.ERROR);
				me.lookupReference('tk2Name').focus();
				return false;
			}
			if (trackingKeydData.tk3Allow == 1 && trackingKeydData.tk3Req == 1 && Ext.isEmpty(me.lookupReference('tk3Name').getValue())) {
				Helper.showMessage("Error", trackingKeydData.tk3Name + " is required", me.getView(), Ext.MessageBox.ERROR);
				me.lookupReference('tk3Name').focus();
				return false;
			}
			if (trackingKeydData.tk4Allow == 1 && trackingKeydData.tk4Req == 1 && Ext.isEmpty(me.lookupReference('tk4Name').getValue())) {
				Helper.showMessage("Error", trackingKeydData.tk4Name + " is required", me.getView(), Ext.MessageBox.ERROR);
				me.lookupReference('tk4Name').focus();
				return false;
			}
			if (trackingKeydData.tk5Allow == 1 && trackingKeydData.tk5Req == 1 && Ext.isEmpty(me.lookupReference('tk5Name').getValue())) {
				Helper.showMessage("Error", trackingKeydData.tk5Name + " is required", me.getView(), Ext.MessageBox.ERROR);
				me.lookupReference('tk5Name').focus();
				return false;
			}
			if (trackingKeydData.tk6Allow == 1 && trackingKeydData.tk6Req == 1 && Ext.isEmpty(me.lookupReference('tk6Name').getValue())) {
				Helper.showMessage("Error", trackingKeydData.tk6Name + " is required", me.getView(), Ext.MessageBox.ERROR);
				me.lookupReference('tk6Name').focus();
				return false;
			}
			if (trackingKeydData.tk7Allow == 1 && trackingKeydData.tk7Req == 1 && Ext.isEmpty(me.lookupReference('tk7Name').getValue())) {
				Helper.showMessage("Error", trackingKeydData.tk7Name + " is required", me.getView(), Ext.MessageBox.ERROR);
				me.lookupReference('tk7Name').focus();
				return false;
			}
			if (trackingKeydData.tk8Allow == 1 && trackingKeydData.tk8Req == 1 && Ext.isEmpty(me.lookupReference('tk8Name').getValue())) {
				Helper.showMessage("Error", trackingKeydData.tk8Name + " is required", me.getView(), Ext.MessageBox.ERROR);
				me.lookupReference('tk8Name').focus();
				return false;
			}
			if (trackingKeydData.tk9Allow == 1 && trackingKeydData.tk9Req == 1 && Ext.isEmpty(me.lookupReference('tk9Name').getValue())) {
				Helper.showMessage("Error", trackingKeydData.tk9Name + " is required", me.getView(), Ext.MessageBox.ERROR);
				me.lookupReference('tk9Name').focus();
				return false;
			}
			if (trackingKeydData.tk10Allow == 1 && trackingKeydData.tk10Req == 1 && Ext.isEmpty(me.lookupReference('tk10Name').getValue())) {
				Helper.showMessage("Error", trackingKeydData.tk10Name + " is required", me.getView(), Ext.MessageBox.ERROR);
				me.lookupReference('tk10Name').focus();
				return false;
			}
		}
		return true;
	},

	onRefreshListBtnClick : function(btn) {
		var me = this;
		// me.lookupReference('timecardExpenseForm').reset();
		me.resetToDefaults();
		me.lookupReference('deleteButton').disable();
		me.getExpenseList(me.timecardHeaderId);
	},

	onCloseBtnClick : function(btn) {
		var me = this;
		me.getView().destroy();
	},

	getExpenseList : function(timecardHeaderId) {
		var me = this;
		if (timecardHeaderId != null && timecardHeaderId >= 0) {
			var expenseListStore = me.getStore('timecardExpenseList');
			expenseListStore.getProxy().setExtraParams({
				'timecardHeaderId' : timecardHeaderId,
				'isOtherExpenseOnly' : 0
			});
			expenseListStore.load();
		}

	},
	/* function is called to save/delete/update/duplicate the form */
	submitFormDetails : function(operation, currentGrid, currentForm, formValues) {
		// add login user id
		formValues.updateUser = Helper.getLoginUserId();
		var me = this;
		// Validating form data
		if (!currentForm.isValid()) {
			return;
		}
		Ext.Ajax.request({
			url : currentForm.url,
			timeout : 360000,
			method : 'POST',
			jsonData : formValues,
			success : function(response) {
				try {
					var record = Ext.decode(response.responseText);

					if (record != undefined) {
						if (currentGrid.modelName != undefined) {
							var modelObj = Ext.create(currentGrid.modelName);
							// copy all record data to model object
							Ext.apply(modelObj.data, record);
							var uniqueFieldNameToSearch = modelObj.getIdProperty();
							var uniqueValueToSearch = modelObj.get(uniqueFieldNameToSearch);
							if (record.message != null && record.message != "") {
								var displayIcon = Ext.Msg.WARNING;
								var displayTitle = 'Warning';
								if (record.message.startsWith('Home State location')) {
									displayIcon = Ext.Msg.ERROR;
									displayTitle = 'Error';
								}
								Ext.Msg.show({
									title : displayTitle,
									msg : record.message,
									buttons : Ext.Msg.OK,
									icon : displayIcon,
									fn : function(btn) {
										if (btn == 'ok') {
											me.saveDateValue = 1;
											if (record.timecardHeaderId != null) {
												me.reloadGrid(currentGrid, currentForm);
											}
											me.resetToDefaults();
											me.lookupReference('deleteButton').disable();
											if (record.timecardHeaderId != 0) {
												if (me.isOneDaySag == null) {
													me.calculateTimecardGross(record);
												}
												
												if (me.isOneDaySag == 1) {
													if (record.expenseCode == "CAR") {
														me.crewTimecardController.lookupReference('autoScaleField').setValue(record.expenseTaxable);
													}
												}
											}
										}
									}
								});
//								Helper.showMessage('Warning', record.message, me.getView(), Ext.MessageBox.ALERT);
							} else {
								me.saveDateValue = 1;
								me.updateStoreRecord(operation, record, currentGrid, currentForm, uniqueFieldNameToSearch, uniqueValueToSearch);
								if (record.timecardHeaderId != null) {
									me.reloadGrid(currentGrid, currentForm);
								}
								me.resetToDefaults();
								me.lookupReference('deleteButton').disable();
								if (record.timecardHeaderId != 0) {
									if (me.isOneDaySag == null) {
										me.calculateTimecardGross(record);
									}
									
									if (me.isOneDaySag == 1) {
										if (record.expenseCode == "CAR") {
											me.crewTimecardController.lookupReference('autoScaleField').setValue(record.expenseTaxable);
										}
									}
								}
							}
							/*if (record.timecardHeaderId != null) {
								me.reloadGrid(currentGrid, currentForm);
							}
							me.resetToDefaults();
							me.lookupReference('deleteButton').disable();
							if (record.timecardHeaderId != 0) {
								if (me.isOneDaySag == null) {
									me.calculateTimecardGross(record);
								}
								
								if (me.isOneDaySag == 1) {
									if (record.expenseCode == "CAR") {
										me.crewTimecardController.lookupReference('autoScaleField').setValue(record.expenseTaxable);
									}
								}
							}*/
						  me.saveDateValue = 0;
						} else {
							// Hide the progress bar upon success of operation
							Ext.MessageBox.hide();
						}
					}
				} catch (ex) {
					// Hide the progress bar upon success of operation
					Ext.MessageBox.hide();
					Ext.Msg.alert('Status', 'Exception: ' + ex.Message);

				}
			},
			failure : function(response) {
				if (response.responseText) {
					Ext.Msg.alert('Error', response.responseText);
				} else {
					//Ext.Msg.alert('Whoops', 'Something wrong happened!');
				}
			}
		});
	},

	calculateTimecardGross : function(record) {
		var me = this;
		var paramsObject = {
			timecardHeaderId : record.timecardHeaderId
		};
		Ext.Ajax.request({
			url : 'expenseController/getTotalGross',
			timeout : 360000,
			method : 'GET',
			params : paramsObject,
			success : function(response) {
				try {
					if (response.responseText != "") {
						var result = Ext.decode(response.responseText);
						Ext.MessageBox.hide();
						var crewTimecardView = Ext.ComponentQuery.query('crewtimecard')[0];
						var crewTimecardViewController = crewTimecardView.getController();
						crewTimecardViewController.lookupReference('employeeGrossField').setValue(result);
					}
				} catch (ex) {
					// Hide the progress bar upon success of operation
					Ext.MessageBox.hide();
					Ext.Msg.alert('Status', 'Exception: ' + ex.Message);

				}
			},
			failure : function(response) {
				if (response.responseText) {
					Ext.Msg.alert('Error', response.responseText);
				} else {
					//Ext.Msg.alert('Whoops', 'Something wrong happened!');
				}
			}
		});
	},

	createDynamicTabIndexes : function(isDomReady) {
		// to change the tabIndexes after form rendered we need to set tabindex of DOM element
		var me = this, wndow = me.getView(), form = wndow.down('form');
		if (form) {
			var formFields = form.getForm().getFields();
			var tbIdx = 1;
			Ext.each(formFields.items, function(field) {
				if (field && field.xtype !== 'hiddenfield' && !field.readOnly && !field.isDisabled() && !field.isHidden() && field.ui !== "default-toolbar" && field.activeUI !== 'toolbar') {
					field.tabIndex = tbIdx;
					if (field.inputEl && isDomReady)
						field.inputEl.dom.tabIndex = tbIdx;
					tbIdx += 1;
				} else {
					if (field.inputEl && isDomReady)
						field.inputEl.dom.tabIndex = -1;
					field.tabIndex = -1;// no tab stop on hidden/disabled/readonly fields
				}
			});

			var saveBtn = form.down('button[reference=saveButton]');
			if (saveBtn) {
				saveBtn.el.dom.tabIndex = tbIdx;
				saveBtn.tabIndex = tbIdx;
			}
		}
	},

	onTrackingKeysBlur : function(field, e) {
		if (!e.shiftKey && e.getKey() === e.TAB) {
			var me = this;
			var maxTrackingKeyId = 10;
			var trackingKeyRef = field.getReference();
			var regexPattern = /\d+/;
			var currTrackingKeyId = trackingKeyRef.match(regexPattern)[0];
			function hasNextTrackingKey(me, trackingKeyId) {
				var maxTrackingKeyId = 10;
				var nextKeyId = ++trackingKeyId;
				var hasTrackingKey = false;

				for (var i = trackingKeyId; i <= maxTrackingKeyId; i++ ) {
					var nextTrackingKey = me.lookupReference('tk' + nextKeyId + 'Name');
					if (nextTrackingKey && !nextTrackingKey.isHidden()) {
						hasTrackingKey = true;
						return true;
					}
				}
				return hasTrackingKey;
			}
			if (currTrackingKeyId && currTrackingKeyId.length > 0 && !Number.isNaN(currTrackingKeyId)) {
				currTrackingKeyId = Number.parseInt(currTrackingKeyId);
				var isNextTrackingKeyAvailable = hasNextTrackingKey(me, currTrackingKeyId);
				if (!isNextTrackingKeyAvailable && me.lookupReference('saveButton')) {
					e.stopEvent();
					me.lookupReference('saveButton').focus();
				}
			}
		}
	},
	
	beforeExpenseClosed :function (panel, eOpts ){
		var me = this;
		var oneDaySagTimecardView = Ext.ComponentQuery.query('onedaysagtimecard')[0];
		if (oneDaySagTimecardView != undefined) {
			if(me.updateCount > 0){
					Ext.MessageBox.show({
					msg : 'Loading, please wait...',
					progressText : 'Please wait...',
					width : 300,
					wait : true,
					waitConfig : {
						interval : 150
					}
				});
				//Helper.showProgressWin('Loading...', 'Please wait...');
				var oneDaySagTimecardViewController = oneDaySagTimecardView.getController();
				oneDaySagTimecardViewController.loadSagOrExtraExistingTimecard(oneDaySagTimecardViewController.timecardHeaderId, oneDaySagTimecardViewController.timecardType, "Refresh");
			}							
		}
	},
	onSaveCCClick : function(btn){
		var me = this;
		me.currentForm = me.lookupReference('timecardExpenseForm');
		var formFieldValues = me.currentForm.getValues();
		var trackingKeyData = Helper.getCurrentTrackingKeyData();
		if (trackingKeyData.tk1Allow == 1) {
			formFieldValues.tk1Allow = 1;
		} else {
			formFieldValues.tk1Allow = 0;
		}
		
		var regExp1 = null;
		if (Helper.getCurrentProjectData().isAllowSpecialCharacterTKValues == 0 && Helper.getCurrentClientData().isAllowSpecialCharacterTKValues == 0) {
			regExp1 = /^[a-zA-Z0-9]*$/;
		} else {
			regExp1 = /^[-a-zA-Z0-9._]*$/;
		}
		
		if (me.isValidContent()) {
			formFieldValues = Helper.prefixTrackingKeySet(formFieldValues);
			if (Helper.getClientType() == 'COMMERCIAL' && me.isOneDaySag != 1) {
				if (!regExp1.test(formFieldValues.tk1Value)) {
					isValid = false;
					Helper.showMessage('Error', "Please Enter Valid #AICP Number" , null, Ext.MessageBox.ERROR);
					return;
				}
			}
		}
		
		var paramsObject = {
			timecardHeaderId : me.timecardHeaderId,
			timecardExpenseId : (formFieldValues.timecardExpenseId != "" ? formFieldValues.timecardExpenseId : null),
			tk1Value : formFieldValues.tk1Value != "" ? formFieldValues.tk1Value : null,
			tk2Value : formFieldValues.tk2Value != "" ? formFieldValues.tk2Value : null,
    		tk3Value : formFieldValues.tk3Value != "" ? formFieldValues.tk3Value : null,
    		tk4Value : formFieldValues.tk4Value != "" ? formFieldValues.tk4Value : null,
    		tk5Value : formFieldValues.tk5Value != "" ? formFieldValues.tk5Value : null,
    		tk6Value : formFieldValues.tk6Value != "" ? formFieldValues.tk6Value : null,
    		tk7Value : formFieldValues.tk7Value != "" ? formFieldValues.tk7Value : null,
    		tk8Value : formFieldValues.tk8Value != "" ? formFieldValues.tk8Value : null,
    		tk9Value : formFieldValues.tk9Value != "" ? formFieldValues.tk9Value : null,
    		tk10Value : formFieldValues.tk10Value != "" ? formFieldValues.tk10Value : null,
    		userId : Helper.getLoginUserId()
		};
		
		Ext.Ajax.request({
				url : "expenseController/saveModifiedTkValues",
				timeout : 360000,
				method : 'POST',
				jsonData : paramsObject,
				success : function(response) {
					try {
						var obj = Ext.decode(response.responseText);
						if(obj.msg!=null){
							me.resetToDefaults();
							me.getExpenseList(me.timecardHeaderId);
							Ext.Msg.alert(obj.status, obj.msg);
					   }
					} catch (ex) {
						// Hide the progress bar upon success of operation
						Ext.MessageBox.hide();
						if (ex.Message) {
						Ext.Msg.alert('Status', 'Exception: ' + ex.Message);
						}
					}
				},
				failure : function(response) {
					if (response.responseText) {
						Ext.Msg.alert('Error', response.responseText);
					}
				}			
			});		
	},
	loadWorkDates: function(expenseCode) {
		var me = this;
		var workDatesFieldSet = me.lookupReference('workDatesFieldSet');

		// Add checkboxes only once
		if (workDatesFieldSet.items.length === 0) {
			var checkboxes = me.generateDateCheckboxes();
			workDatesFieldSet.add(checkboxes);
		}
		var isKITN = (expenseCode === 'KITN');
		var timecardType = (Helper.getTimecardType() === 'CREW');
		// Toggle other fields based on expenseCode
		me.lookupReference('otherDateField').setVisible(isKITN);
		me.lookupReference('expenseDateField').setVisible((isKITN && timecardType) ? false : true);

		var otherDateValue = me.lookupReference('otherDateField').getRawValue();
		if (isKITN && otherDateValue !== null && otherDateValue !== '') {
			me.lookupReference('expenseQuantityField').enable();
		} else {
			me.lookupReference('expenseQuantityField').disable();
		}

		// Only show checkboxes if KITN and workDates exist
		if (isKITN && timecardType && me.workDates && me.workDates.length > 0) {
			me.isOtherDateUpdate = 0;
			me.getKitRentalDatesForEmployee();
			for (var i = 0; i < 7; i++) {
				var checkboxRef = me.lookupReference('date' + i + 'Name');
				if (checkboxRef) {
					if (i < me.workDates.length) {
						checkboxRef.setFieldLabel(me.workDates[i]);
						checkboxRef.setValue(false); // reset selection
						checkboxRef.show();
					} else {
						checkboxRef.setValue(false);
						checkboxRef.hide();
					}
				}
			}
		} else {
			// Hide all checkboxes if not KITN or no workDates
			me.resetWorkDateCheckboxes();
		}
	},
	
	onSaveValidateForm : function(btn) {
		var me = this;
		return me.onSaveBtnClick(btn);
	},

	onDateFieldChange : function () {
		var me = this;
		var dateField = me.lookupReference('otherDateField');
		if(dateField.getRawValue() != null && dateField.getRawValue() != ''){
			me.lookupReference('expenseQuantityField').enable();
			for (var k = 0; k < me.workDates.length; k++) {
				var selection = me.lookupReference('date' + k + 'Name').getValue();
				if (selection) {
					me.lookupReference('date' + k + 'Name').setRawValue(false);
				}
			}
		}
	},

	generateDateCheckboxes: function () {
		var me = this;
		var checkboxes = [];

		// Timecard work date checkboxes (up to 7)
		for (var i = 0; i < 7; i++) {
			checkboxes.push({
				xtype: 'checkbox',
				margin: i === 0 ? '3 0 5 0' : '3 0 5 ' + (40 + i * 2),
				fieldLabel: 'Date' + (i + 1),
				reference: 'date' + i + 'Name',
				name: 'date' + (i + 1) + 'Value',
				checked: false,
				hidden: true,
				listeners: {
					change: 'onDateCheckBoxChange'
				}
			});
		}

		// Generate disabledDates pattern for all non-Saturdays and current week
		var startOfWeek = Ext.Date.parse(me.startOfWeek, 'Y-m-d');
		var minDate = Ext.Date.add(startOfWeek, Ext.Date.DAY, -180);
		var maxDate = Ext.Date.add(startOfWeek, Ext.Date.DAY, 180);

		var disabledPatterns = [];

		var current = Ext.Date.clone(minDate);
		while (current <= maxDate) {
			var isSaturday = current.getDay() === 6;
			var isInCurrentWeek =
				current >= startOfWeek &&
				current <= Ext.Date.add(startOfWeek, Ext.Date.DAY, 6);

			if (!isSaturday || isInCurrentWeek) {
				var pattern = '^' + Ext.Date.format(current, 'Y-m-d') + '$';
				disabledPatterns.push(pattern);
			}
			current = Ext.Date.add(current, Ext.Date.DAY, 1);
		}

		// Add Other Date field
		checkboxes.push({
			xtype: 'datefield',
			fieldLabel: 'Other Weekending Date',
			reference: 'otherDateField',
			format: 'Y-m-d',
			formatText: '',
			width: 230,
			labelWidth: 130,
			margin: '3 0 5 30',
			allowBlank: true,
			name: 'otherDate',
			hidden: true,
			msgTarget: 'none',
			minValue: minDate,
			maxValue: maxDate,
			disabledDates: disabledPatterns,
			listeners: {
				change: 'onOtherDateFieldChange'
			}
		});
		return checkboxes;
	},

	onDateCheckBoxChange: function (checkbox, newValue) {
		var me = this;
		var otherDateField = me.lookupReference('otherDateField');
		me.prevOtherDateField = null;
		var otherDatesFieldSet = me.lookupReference('otherDatesFieldSet');
		var quantityField = me.lookupReference('expenseQuantityField');
		var rateField = me.lookupReference('expenseRateField');
		var amtField = me.lookupReference('expenseTaxableField');
		if (newValue) {
			// Clear Other Date field and checkboxes
			if (otherDateField) {
				otherDateField.setValue(null);
			}
			if (otherDatesFieldSet) {
				otherDatesFieldSet.removeAll();
			}

			// Re-enable Work Date checkboxes
			me.showWorkDateCheckboxes(true);
		}

		// Update checkbox labels based on me.workDates
		var workDates = me.workDates || [];
		for (var i = 0; i < 7; i++) {
			var cb = me.lookupReference('date' + i + 'Name');
			if (cb) {
				if (i < workDates.length) {
					// Format to 'm/d/y' (e.g., 04/07/25)
					var dateObj = Ext.Date.parse(workDates[i], 'Y-m-d') || Ext.Date.parse(workDates[i], 'd-m-Y');
					cb.setFieldLabel(dateObj ? Ext.Date.format(dateObj, 'm/d/y') : workDates[i]);
					cb.setVisible(true);
				} else {
					cb.setVisible(false);
					cb.setValue(false);
				}
			}
		}

		// Count how many checkboxes are selected from Work Dates
		var selectedCount = 0;
		for (var j = 0; j < 7; j++) {
			var cbx = me.lookupReference('date' + j + 'Name');
			if (cbx && cbx.getValue()) {
				selectedCount++;
			}
		}

		if (selectedCount > 0) {
			quantityField.setValue(me.negativeQuantityValue == null ? selectedCount : me.negativeQuantityValue);
			quantityField.setReadOnly(true);
			if (rateField) {
				var total = selectedCount * rateField.getValue();
				amtField.setValue(total);
			}
		} else {
			quantityField.setValue(null);
			quantityField.setReadOnly(false);
			if (rateField) {
				var total = selectedCount * rateField.getValue();
				amtField.setValue(total);
			}
		}
	},

	// Handle change event for the "Other Date" field
    onOtherDateFieldChange: function(datefield, newDate, oldDate) {
        var me = this;
        var otherDatesFieldSet = me.lookupReference('otherDatesFieldSet');

		// To prevent execution during reset or missing refs
		if ((!me.getView().rendered || !otherDatesFieldSet || !newDate) && (me.saveDateValue == 1)) {
			return;
		}
		var expenseCombo = me.lookupReference('expenseCombo');
		if (newDate == null) {
			me.prevOtherDateField = null;
			otherDatesFieldSet.removeAll();
			me.showOnlyRelevantWorkDateCheckboxes(false);
			me.lookupReference('expenseQuantityField').setReadOnly(false);
			if (expenseCombo) {
				me.lookupReference('expenseQuantityField').setValue(expenseCombo.selection.data.expenseCode === 'KITN' ? null : me.lookupReference('expenseQuantityField').getValue());
			}
			// Destroy any existing tooltip when field is cleared
			if (me.invalidDateTooltip) {
				me.invalidDateTooltip.destroy();
				me.invalidDateTooltip = null;
			}
			return;
		} else if (!Ext.isDate(newDate) || isNaN(newDate.getTime())) {
			// Invalid format - show custom format error tooltip
			var rawValue = datefield.getRawValue();
			if (rawValue && rawValue.trim() !== '') {
				// Destroy any existing tooltip
				if (me.invalidDateTooltip) {
					me.invalidDateTooltip.destroy();
					me.invalidDateTooltip = null;
				}
				// Create custom format error tooltip
				me.invalidDateTooltip = Ext.create('Ext.tip.ToolTip', {
					target: datefield.getEl(),
					html: 'Please enter date in format YYYY-MM-DD',
					anchor: 'top',
					dismissDelay: 5000,
					autoHide: true
				});
			}
			return;
		}
		// Date constraints
		var startOfWeek = Ext.Date.parse(me.startOfWeek, 'Y-m-d');
		var minDate = Ext.Date.add(startOfWeek, Ext.Date.DAY, -180);
		var maxDate = Ext.Date.add(startOfWeek, Ext.Date.DAY, 180);
		var tooltipText;
		// Invalid date case: not in range or not Saturday
		if (newDate < minDate || newDate > maxDate || newDate.getDay() !== 6) {
			// Destroy any existing tooltip before creating new
			if (me.invalidDateTooltip) {
				me.invalidDateTooltip.destroy();
				me.invalidDateTooltip = null;
			}
			tooltipText = 'Please select a Saturday within 6 months range.';
			// Show tooltip on hover
			me.invalidDateTooltip = Ext.create('Ext.tip.ToolTip', {
				target: datefield.getEl(),
				html: tooltipText,
				anchor: 'top',
				dismissDelay: 5000,
				autoHide: true
			});
			return;
		}

		// Check if Saturday is in current week
		if (startOfWeek) {
			var isSaturday = newDate.getDay() === 6;
			var isInSameWeek = newDate >= startOfWeek && newDate <= Ext.Date.add(startOfWeek, Ext.Date.DAY, 6);
			if (isSaturday && isInSameWeek) {
				// Destroy any existing tooltip before creating new
				if (me.invalidDateTooltip) {
					me.invalidDateTooltip.destroy();
					me.invalidDateTooltip = null;
				}
				tooltipText = 'Other weekending date cannot be a Saturday in the current week.';
				// Show tooltip on hover
				me.invalidDateTooltip = Ext.create('Ext.tip.ToolTip', {
					target: datefield.getEl(),
					html: tooltipText,
					anchor: 'top',
					dismissDelay: 5000,
					autoHide: true
				});
				return;
			}
		}

		// Valid date: remove any existing tooltip
		if (me.invalidDateTooltip) {
			me.invalidDateTooltip.destroy();
			me.invalidDateTooltip = null;
		}
		//if (!otherDatesFieldSet) return;
        // Clear existing Other Date checkboxes
        otherDatesFieldSet.removeAll();

        // If no date selected, show and enable workDates and return
        if (!newDate) {
            //me.showWorkDateCheckboxes(true, false);  // show and enable
			me.showOnlyRelevantWorkDateCheckboxes(false);
            me.lookupReference('expenseQuantityField').setReadOnly(false);
			me.lookupReference('expenseQuantityField').setValue(null);
            return;
        }

		// Ensure it's a Saturday
        //if (newDate.getDay() !== 6) return;

        // Hide and disable work date checkboxes
        me.clearWorkDateCheckboxes();
        //me.showWorkDateCheckboxes(true, true); // show + disable
		me.showOnlyRelevantWorkDateCheckboxes(true); // only relevant & disable

		// Get previous Sunday
        var startDate = Ext.Date.add(newDate, Ext.Date.DAY, -6);
        var currentWeekDates = me.workDates || [];

        for (var i = 0; i < 7; i++) {
            (function(index) {
                var date = Ext.Date.add(startDate, Ext.Date.DAY, index);
                var formattedDate = Ext.Date.format(date, 'm/d/y');
                var isCurrentWeekDate = currentWeekDates.indexOf(formattedDate) !== -1;

                otherDatesFieldSet.add({
                    xtype: 'checkbox',
                    fieldLabel: formattedDate,
                    margin: index === 0 ? '3 0 5 0' : '3 0 5 ' + (40 + index * 2),
                    name: 'otherDateCheckbox' + index,
                    reference: 'otherDateCheckbox' + index,
                    disabled: isCurrentWeekDate,
                    checked: false,
                    listeners: {
                        change: function(cb, checked) {
                            me.clearWorkDateCheckboxes();

                            var anyChecked = false;
                            var selectedCount = 0;

                            for (var j = 0; j < 7; j++) {
                                var ref = me.lookupReference('otherDateCheckbox' + j);
                                if (ref && ref.getValue()) {
                                    anyChecked = true;
                                    selectedCount++;
                                }
                            }

                            me.setWorkDateCheckboxesDisabled(anyChecked);

                            var qtyField = me.lookupReference('expenseQuantityField');
							var rateField = me.lookupReference('expenseRateField');
							var amtField = me.lookupReference('expenseTaxableField');
                            if (qtyField) {
                                if (anyChecked) {
                                    qtyField.setValue(me.negativeQuantityValue == null ? selectedCount : me.negativeQuantityValue);
                                    qtyField.setReadOnly(true);
									if (rateField) {
										var total = selectedCount * rateField.getValue();
										amtField.setValue(total);
									}
                                } else {
                                    qtyField.setValue(null);
                                    qtyField.setReadOnly(false);
									if (rateField) {
										var total = selectedCount * rateField.getValue();
										amtField.setValue(total);
									}
                                }
                            }
                        },
                        scope: me
                    }
                });
            })(i);
        }
		if (oldDate != null && newDate != null && oldDate != newDate) {
			var qtyField = me.lookupReference('expenseQuantityField');
			var rateField = me.lookupReference('expenseRateField');
			var amtField = me.lookupReference('expenseTaxableField');
			if (qtyField) {
				qtyField.setValue(null);
				qtyField.setReadOnly(false);
				if (rateField) {
					var total = 0 * rateField.getValue();
					amtField.setValue(total);
				}
			}
		}

        // Enable work date checkboxes after checkbox creation
        me.setWorkDateCheckboxesDisabled(false);
		if (me.eorEmployeeId != null) {
			var otherDateValue = me.lookupReference('otherDateField').getValue();
			if (me.isOtherDateUpdate === 0) {
				me.paidDatesCheck(otherDatesFieldSet, 0);
			} else if (me.isOtherDateUpdate === 1 && me.prevOtherDateField != null && !Ext.Date.isEqual(me.prevOtherDateField, otherDateValue)) {
				me.paidDatesCheck(otherDatesFieldSet, 0);
				me.prevOtherDateField = otherDateValue;
			} else if (me.isOtherDateUpdate === 1 && me.prevOtherDateField == null) {
				me.paidDatesCheck(otherDatesFieldSet, 0);
				me.prevOtherDateField = otherDateValue;
			}
		}
    },

	setWorkDateCheckboxesDisabled: function(disabled) {
		for (var i = 0; i < 7; i++) {
			var cb = this.lookupReference('date' + i + 'Name');
			if (cb) {
				cb.setDisabled(disabled);
			}
		}
	},

	// Show or hide work date checkboxes
	showWorkDateCheckboxes: function(show, disable) {
		for (var i = 0; i < 7; i++) {
			var checkbox = this.lookupReference('date' + i + 'Name');
			if (checkbox) {
				checkbox.setVisible(show);
				checkbox.setDisabled(!!disable); // disable if needed
				if (!show) checkbox.setValue(false);
			}
		}
	},
	// Clear all work date checkboxes
	clearWorkDateCheckboxes: function(disableToo) {
		for (var i = 0; i < 7; i++) {
			var checkbox = this.lookupReference('date' + i + 'Name');
			if (checkbox) {
				checkbox.setValue(false);
				if (disableToo) checkbox.setDisabled(true);
				else checkbox.setDisabled(false);
			}
		}
	},
	
	resetWorkDateCheckboxes: function () {
		var me = this;
		// Remove any dynamically added checkboxes
		var workDatesFieldSet = me.lookupReference('workDatesFieldSet');
		if (workDatesFieldSet) {
			workDatesFieldSet.removeAll();
		}
		// Reset and hide Work Date checkboxes
		for (var i = 0; i < 7; i++) {
			var workDateRef = me.lookupReference('date' + i + 'Name');
			if (workDateRef) {
				workDateRef.setValue(false);
				workDateRef.hide();
			}
		}
		// Remove Other Date checkboxes if the fieldset exists
		var otherDatesFieldSet = me.lookupReference('otherDatesFieldSet');
		if (otherDatesFieldSet) {
			otherDatesFieldSet.removeAll();
		}
		var otherDateField = me.lookupReference('otherDateField');
		if (otherDateField) {
			otherDateField.setValue(null);
		}
		//me.lookupReference('expenseQuantityField').setValue(null);
		me.lookupReference('expenseQuantityField').enable();
		me.lookupReference('expenseQuantityField').setReadOnly(false);
	},

	showOnlyRelevantWorkDateCheckboxes: function(disable) {
		var me = this;
		var workDates = me.workDates || [];

		for (var i = 0; i < 7; i++) {
			var checkbox = me.lookupReference('date' + i + 'Name');
			if (checkbox) {
				if (i < workDates.length) {
					var parsedDate =
						Ext.Date.parse(workDates[i], 'Y-m-d') ||
						Ext.Date.parse(workDates[i], 'd-m-Y') ||
						Ext.Date.parse(workDates[i], 'Y/m/d') ||
						Ext.Date.parse(workDates[i], 'd/m/Y');

					var formatted = parsedDate ? Ext.Date.format(parsedDate, 'm/d/Y') : workDates[i];

					checkbox.setFieldLabel(formatted);
					checkbox.setDisabled(!!disable);
					checkbox.setVisible(true);
				} else {
					checkbox.setValue(false);
					checkbox.setVisible(false);
				}
			}
		}
	},
	onViewReimbBtnClick: function (btn, documentId, record) {
		if (!documentId) {
			Ext.Msg.alert('Missing', 'No documentId on this row.');
			return;
		}
		var paramsObject = {
			importFileReference : documentId
		};
		Ext.Ajax.request({
			url : "timecardController/getImportFileByBatchId",
			timeout : 360000,
			method : 'POST',
			headers : {
				"Accept" : "application/json"
			},
			jsonData : paramsObject,
			success : function(response) {
				try {
					Ext.create('CapsPay.view.common.PdfViewerWindow', {
						pdfUrl:  response.responseText,
						title: 'View Reimbursement Document - ' + (record ? record.get('expenseCode') : ''),
						allowDownload: false,
						allowPrint: false
					}).show();
				} catch (ex) {
					if (ex.Message) {
						Ext.Msg.alert('Error', 'Exception: ' + ex.Message);
					}
				}
			},failure: function(response) {
				if (response.responseText) {
					Ext.Msg.alert('Error', response.responseText);
				}
			}
		});
	},
	onViewReimbBtnClickHandler: function (btn, passedRec) {
		var me = this;

		// 1) Find the current record from common contexts
		var vm   = btn.lookupViewModel && btn.lookupViewModel();
		var rec  = passedRec
			|| (btn.getWidgetRecord && btn.getWidgetRecord())
			|| (vm && vm.get && vm.get('record'))
			|| (function () { var g = btn.up('grid'); return g && g.getSelection && g.getSelection()[0]; })()
			|| (function () { var f = btn.up('form'); return f && f.getRecord && f.getRecord(); })();

		// 2) Get the documentId from the record OR a nearby field
		var documentId = rec && rec.get ? rec.get('documentId') : null;

		// Prefer a field with reference/name "documentId" if present
		if (!documentId) {
			var holder = btn.up('[referenceHolder=true]') || btn.up();
			var refCmp = me.lookupReference && me.lookupReference('documentIdField'); // expect this to be a form field
			var fld    = (refCmp && refCmp.isFormField) ? refCmp
				: (holder && holder.down ? holder.down('[name=documentId]') : null);
			documentId = fld && fld.getValue ? fld.getValue() : documentId;
		}

		if (!documentId) {
			Ext.Msg.alert('Missing', 'No document is associated with this item.');
			return;
		}

		var expenseCode = rec && rec.get ? (rec.get('expenseCode') || '') : '';

		var paramsObject = {
			importFileReference : documentId
		};
		Ext.Ajax.request({
			url : "timecardController/getImportFileByBatchId",
			timeout : 360000,
			method : 'POST',
			headers : {
				"Accept" : "application/json"
			},
			jsonData : paramsObject,
			success : function(response) {
				try {
					Ext.create('CapsPay.view.common.PdfViewerWindow', {
						pdfUrl:  response.responseText,
						title: 'View Reimbursement Document - ' + (expenseCode ? expenseCode : ''),
						allowDownload: false,
						allowPrint: false
					}).show();
				} catch (ex) {
					if (ex.Message) {
						Ext.Msg.alert('Error', 'Exception: ' + ex.Message);
					}
				}
			},failure: function(response) {
				if (response.responseText) {
					Ext.Msg.alert('Error', response.responseText);
				}
			}
		});
	},

	paidDatesCheck : function(otherDatesFieldSet, isUpdate) {
		var me = this;
		me.getPaidDatesForEmployee(me.eorEmployeeId, function (dateList) {
			if (dateList === null) {
				return; // server error already handled
			}
			var allCheckBoxes = otherDatesFieldSet.query('checkbox');
			if (dateList.length > 0) {
				me.paidDates = dateList;
				var selectedCount = 0;

				for (var j = 0; j < allCheckBoxes.length; j++) {
					var cb = allCheckBoxes[j];
					var cbDate = cb.getFieldLabel();
					var isApiDate = Ext.Array.some(dateList, function(apiDate) {
						var formattedApiDate = Ext.Date.format(new Date(apiDate), 'm/d/y');
						return formattedApiDate === cbDate;
					});
					if (isUpdate === 0) {
						if (isApiDate) {
							cb.setValue(true);
							cb.setDisabled(false);
							selectedCount++;
						} else {
							cb.setValue(false);
							cb.setDisabled(true);
						}
					}
                    // else if (isUpdate === 1 && !isApiDate) {
					// 	cb.setDisabled(true);
					// }
				}
				// if no matches found, disable everything
				if (selectedCount === 0 && isUpdate === 0) {
					Ext.Array.each(allCheckBoxes, function(cb) {
						cb.setValue(false);
						cb.setDisabled(true);
					});
				}
			} else if (dateList.length === 0) {
				me.paidDates = [];
				// disable all checkboxes if no paid dates
				if (isUpdate === 0) {
					Ext.Array.each(allCheckBoxes, function(cb) {
						cb.setValue(false);
						cb.setDisabled(true);
					});
				} else if (isUpdate === 1) {
					Ext.Array.each(allCheckBoxes, function(cb) {
						cb.setDisabled(true);
					});
				}
			}
		});
	},

	getPaidDatesForEmployee : function(eorEmployeeId, callback) {
		Ext.Ajax.request({
			url : 'expenseController/getPaidDatesForEmployee',
			timeout: 36000,
			method : 'GET',
			params : {
				'clientId' : Helper.getClientId(),
				'eorEmployeeId' : eorEmployeeId
			},
			success : function(response, opts) {
				var result = response.responseText;
				if (result == "") {
					if (callback) {
						callback([]);
					}
					return;
				} else {
					// Decode the JSON response
					var data = Ext.decode(response.responseText);
					if (callback) {
						callback(data);
					}
				}
			},
			failure : function(response, opts) {
				Ext.Msg.alert('Error', 'Server error occurred. Please contact capspay support.');
				if (callback) {
					callback(null);
				}
			}
		});
	},

	getKitRentalDatesForEmployee:function () {
		var me = this;
		Ext.Ajax.request({
			url : 'expenseController/getKitRentalDatesForEmployee',
			timeout: 36000,
			method : 'GET',
			params : {
                'clientId' : Helper.getClientId(),
				'eorEmployeeId' : me.eorEmployeeId
			},
			success : function(response, opts) {
				var result = response.responseText;
				if (result != "") {
					var rentalDates = Ext.decode(response.responseText);
					me.existingRentalDates = rentalDates;
				} else {
					me.existingRentalDates = [];
				}
			},
			failure : function(response, opts) {
				Ext.Msg.alert('Error', 'Server error occurred. Please contact capspay support.');
			}
		});
	}
});