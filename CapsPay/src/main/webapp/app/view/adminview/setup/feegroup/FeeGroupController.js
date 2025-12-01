Ext.define('CapsPay.view.adminview.setup.feegroup.FeeGroupController', {
	extend: 'Ext.app.ViewController',
	mixins: ['CapsPay.util.CommonToolbarFunction'],
	alias: 'controller.setup-feegroup-viewctrl',

	init: function() {
		var me = this;
		me.getView().on({
			activate: me.onViewActivate,
			scope: me
		});
		me.initViewModel();
	},

	/**
	 * Initialize view model with permission-based access control
	 * Users with CfFee_Group_RO have read-only access
	 * Users with CfFee_Group or admin access have full edit permissions
	 */
	initViewModel: function() {
		var me = this;

		// Check if user has read-only permission (CfFee_Group_RO) but not edit permission
		// Admin users and users with CfFee_Group permission get full access
		// Pattern follows FeeType implementation
		if (!Permission.getIsMasterAdmin() && !Permission.isUserAuthorized('CfFeeGroup', null) && Permission.isUserAuthorized('CfFeeGroup_RO', null)) {
			// Set all form fields to read-only
			me.setFormFieldsReadOnly(true);

			// Disable action buttons
			me.setActionButtonsDisabled(true);
		}
	},

	/**
	 * Set all form fields to read-only or editable
	 * @param {Boolean} readOnly - true to set fields as read-only, false to make them editable
	 */
	setFormFieldsReadOnly: function(readOnly) {
		var me = this;

		// Set date fields to read-only
		var arrivalStartDate = me.lookupReference('arrivalStartDateField');
		if (arrivalStartDate) {
			arrivalStartDate.setReadOnly(readOnly);
		}

		var arrivalEndDate = me.lookupReference('arrivalEndDateField');
		if (arrivalEndDate) {
			arrivalEndDate.setReadOnly(readOnly);
		}

		// Set cap amount field to read-only
		var capAmount = me.lookupReference('capAmountField');
		if (capAmount) {
			capAmount.setReadOnly(readOnly);
		}
	},

	/**
	 * Enable or disable action buttons based on permissions
	 * @param {Boolean} disabled - true to disable buttons, false to enable them
	 */
	setActionButtonsDisabled: function(disabled) {
		var me = this,
			form = me.lookupReference('feeGroupForm');

		// Disable fee type association buttons (these have references in FeeGroupForm)
		var addFeeTypesBtn = me.lookupReference('addFeeTypesBtn');
		if (addFeeTypesBtn) {
			addFeeTypesBtn.setDisabled(disabled);
		}

		var removeFeeTypesBtn = me.lookupReference('removeFeeTypesBtn');
		if (removeFeeTypesBtn) {
			removeFeeTypesBtn.setDisabled(disabled);
		}

		var submitFeeTypesBtn = me.lookupReference('submitFeeTypesBtn');
		if (submitFeeTypesBtn) {
			submitFeeTypesBtn.setDisabled(disabled);
		}
	},

	onViewActivate: function() {
		var me = this;
		var yearCombo = me.lookupReference('yearFilterCombo');
		var currentYear = yearCombo ? yearCombo.getValue() : new Date().getFullYear();
		me.loadFeeGroupsForYear(currentYear);
	},

	afterViewRender: function() {
		var me = this;
		me.loadDistinctYears(function(selectedYear) {
			if (selectedYear) {
				me.loadFeeGroupsForYear(selectedYear);
			}
		});

		Ext.defer(function() {
			me.loadSubscribedFeeTypesAutomatically();
			me.loadAvailableFeeTypesAutomatically();
		}, 1000, me);
	},

	onRefreshFeeGroupGrid: function() {
		var me = this;
		var yearCombo = me.lookupReference('yearFilterCombo');
		var currentYear = yearCombo ? yearCombo.getValue() : new Date().getFullYear();
		me.loadFeeGroupsForYear(currentYear);
	},

	onRefreshBtnClick: function() {
		var me = this;
		me.onRefreshFeeGroupGrid();
	},

	loadSubscribedFeeTypesAutomatically: function() {
		var me = this;
		var subscribedGrid = me.lookupReference('subscribedFeeTypesGrid');
		if (!subscribedGrid) {
			return;
		}

		var subscribedStore = subscribedGrid.getStore();

		Ext.Ajax.request({
			url: 'feeTypeGroupController/getFeeTypeGroupList',
			method: 'GET',
			params: {
				_dc: new Date().getTime()
			},
			success: function(response) {
				var result = Ext.decode(response.responseText);

				if (result.success) {
					var rawData = result.data || [];

					if (rawData.length === 0) {
						subscribedStore.loadData([]);
						return;
					}

					var mappedData = rawData.map(function(item) {
						return {
							feeTypeGroupId: item.feeTypeGroupId,
							feeTypeId: item.feeTypeId,
							feeType: item.feeType || '',
							description: item.description || ''
						};
					});

					subscribedStore.loadData(mappedData);
				} else {
					Helper.showMessage('Error', result.message, null, Ext.MessageBox.ERROR);
				}
			},
			failure: function(response) {
				Helper.showMessage('Error', 'Failed to load subscribed fee types', null, Ext.MessageBox.ERROR);
			}
		});
	},

	loadAvailableFeeTypesAutomatically: function() {
		var me = this;
		var availableGrid = me.lookupReference('availableFeeTypesGrid');
		if (!availableGrid) {
			return;
		}

		var availableStore = availableGrid.getStore();

		Ext.Ajax.request({
			url: 'feeTypeGroupController/getFeesNotAssociatedToFeeTypeGroup',
			method: 'GET',
			params: {
				_dc: new Date().getTime()
			},
			success: function(response) {
				var result = Ext.decode(response.responseText);

				if (result.success) {
					var rawData = result.data || [];

					var mappedData = rawData.map(function(item) {
						var feeTypeValue = item.feeType || (item.feeTypeObj ? item.feeTypeObj.feeType : null) || 'Fee Type ' + item.feeTypeId;
						var descriptionValue = item.description || (item.feeTypeObj ? item.feeTypeObj.description : null) || '';

						return {
							feeTypeId: item.feeTypeId,
							feeType: feeTypeValue,
							description: descriptionValue
						};
					});
					availableStore.loadData(mappedData);
				} else {
					Helper.showMessage('Error', result.message, null, Ext.MessageBox.ERROR);
				}
			},
			failure: function(response) {
				Helper.showMessage('Error', 'Failed to load available fee types', null, Ext.MessageBox.ERROR);
			}
		});
	},

	loadDistinctYears: function(callback) {
		var me = this;

		Ext.Ajax.request({
			url: 'feePeriodController/getDistinctYears',
			method: 'GET',
			params: {
				_dc: new Date().getTime()
			},
			success: function(response) {
				var result = Ext.decode(response.responseText);

				if (result.success && result.data && result.data.length > 0) {
					var yearData = [];
					Ext.each(result.data, function(yearValue) {
						yearData.push({
							year: yearValue,
							displayYear: String(yearValue)
						});
					});

					var yearStore = me.getStore('yearComboList');
					if (yearStore) {
						yearStore.loadData(yearData);

						var currentYear = new Date().getFullYear();
						var yearCombo = me.lookupReference('yearFilterCombo');
						if (yearCombo) {
							var selectedYear;
							var currentYearRecord = yearStore.findRecord('year', currentYear);
							if (currentYearRecord) {
								selectedYear = currentYear;
								yearCombo.suspendEvents();
								yearCombo.setValue(currentYear);
								yearCombo.resumeEvents();
							} else if (yearData.length > 0) {
								selectedYear = yearData[yearData.length - 1].year;
								yearCombo.suspendEvents();
								yearCombo.setValue(selectedYear);
								yearCombo.resumeEvents();
							}

							if (callback) callback(selectedYear);
						}
					}
				} else {
					var currentYear = new Date().getFullYear();
					var fallbackData = [
						{ year: currentYear, displayYear: String(currentYear) }
					];

					var yearStore = me.getStore('yearComboList');
					if (yearStore) {
						yearStore.loadData(fallbackData);
					}

					var yearCombo = me.lookupReference('yearFilterCombo');
					if (yearCombo) {
						yearCombo.suspendEvents();
						yearCombo.setValue(currentYear);
						yearCombo.resumeEvents();
					}

					if (callback) callback(currentYear);
				}
			},
			failure: function(response) {
				var currentYear = new Date().getFullYear();
				var fallbackData = [
					{ year: currentYear, displayYear: String(currentYear) }
				];

				var yearStore = me.getStore('yearComboList');
				if (yearStore) {
					yearStore.loadData(fallbackData);
				}

				var yearCombo = me.lookupReference('yearFilterCombo');
				if (yearCombo) {
					yearCombo.suspendEvents();
					yearCombo.setValue(currentYear);
					yearCombo.resumeEvents();
				}

				Helper.showMessage('Warning', 'Failed to load years from backend. Using current year.', null, Ext.MessageBox.WARNING);

				if (callback) callback(currentYear);
			}
		});
	},

	refreshYearComboIfNeeded: function(targetYear, callback) {
		var me = this;
		var yearStore = me.getStore('yearComboList');
		var yearCombo = me.lookupReference('yearFilterCombo');

		if (!yearStore || !yearCombo) {
			if (callback) callback();
			return;
		}

		var existingYear = yearStore.findRecord('year', targetYear);

		if (existingYear) {
			yearCombo.suspendEvents();
			yearCombo.setValue(targetYear);
			yearCombo.resumeEvents();
			if (callback) callback();
		} else {
			Ext.Ajax.request({
				url: 'feePeriodController/getDistinctYears',
				method: 'GET',
				params: {
					_dc: new Date().getTime()
				},
				success: function(response) {
					var result = Ext.decode(response.responseText);

					if (result.success && result.data && result.data.length > 0) {
						var yearData = [];
						Ext.each(result.data, function(yearValue) {
							yearData.push({
								year: yearValue,
								displayYear: String(yearValue)
							});
						});

						yearStore.loadData(yearData);

						yearCombo.suspendEvents();
						yearCombo.setValue(targetYear);
						yearCombo.resumeEvents();

						if (callback) callback();
					} else {
						if (callback) callback();
					}
				},
				failure: function(response) {
					if (callback) callback();
				}
			});
		}
	},

	onYearChange: function(combo, newValue, oldValue) {
		var me = this;
		if (newValue) {
			me.loadFeeGroupsForYear(newValue);
		}
	},

	loadFeeGroupsForYear: function(year) {
		var me = this;
		var store = me.getStore('setupFeeGroupList');

		if (!store) {
			return;
		}

		Ext.Ajax.request({
			url: 'feePeriodController/getFeePeriodList',
			method: 'GET',
			params: {
				year: year,
				_dc: new Date().getTime()
			},
			success: function(response) {
				var result = Ext.decode(response.responseText);

				if (result.success) {
					var rawData = result.data || [];
					var filteredData = [];
					var expectedYear = parseInt(year, 10);

					rawData.forEach(function(record) {
						if (record.startDate) {
							var dateStr = record.startDate;
							var yearFromDate = null;

							if (typeof dateStr === 'string' && /^\d{4}-\d{2}-\d{2}$/.test(dateStr)) {
								yearFromDate = parseInt(dateStr.substring(0, 4), 10);
							}

							if (yearFromDate === expectedYear) {
								filteredData.push(record);
							}
						}
					});

					var filteredResult = {
						success: result.success,
						message: result.message,
						data: filteredData
					};

					store.loadRawData(filteredResult);
				} else {
					Helper.showMessage('Error', result.message, null, Ext.MessageBox.ERROR);
				}
			},
			failure: function(response) {
				Helper.showMessage('Error', 'Failed to load fee periods', null, Ext.MessageBox.ERROR);
			}
		});
	},

	onGridRecordSelect: function(view, selectedRecord, item, index, event) {
		var me = this;

		if (!selectedRecord) {
			return;
		}

		var clickedFeeGroupId = selectedRecord.get('feeGroupId');
		var grid = me.lookupReference('feeGroupGrid');
		var selModel = grid.getSelectionModel();

		// Toggle selection if clicking the same record
		if (me.currentFeeGroupId && me.currentFeeGroupId === clickedFeeGroupId) {
			selModel.deselect(selectedRecord);

			var form = me.lookupReference('feeGroupForm');
			if (form) {
				form.reset();
				me.disableButtonsOnListReload(form);
			}

			me.currentFeeGroupId = null;
			me.currentForm = null;
			return;
		}

		// Load new record
		me.currentFeeGroupId = clickedFeeGroupId;
		me.currentForm = me.lookupReference('feeGroupForm');

		if (me.currentForm) {
			me.currentForm.loadRecord(selectedRecord);
			me.enableButtonsOnRecordSelection(me.currentForm);

			// Apply read-only restrictions if user has only read-only permission
			if (!Permission.getIsMasterAdmin() && !Permission.isUserAuthorized('CfFee_Group', null) && Permission.isUserAuthorized('CfFee_Group_RO', null)) {
				me.setActionButtonsDisabled(true);
			}
		}
	},

	onAddFeeTypes: function(btn) {
		var me = this;

		// Check permissions before allowing add
		if (!Permission.getIsMasterAdmin() && !Permission.isUserAuthorized('CfFee_Group', null)) {
			Helper.showMessage('Access Denied', 'You do not have permission to modify fee type associations.', null, Ext.MessageBox.WARNING);
			return;
		}

		var availableGrid = me.lookupReference('availableFeeTypesGrid');
		var subscribedGrid = me.lookupReference('subscribedFeeTypesGrid');
		var selection = availableGrid.getSelection();

		if (selection.length === 0) {
			Helper.showMessage('Information', 'Please select at least one fee type to add.', null, Ext.MessageBox.INFO);
			return;
		}

		Ext.Array.each(selection, function(record) {
			var rawId = record.get('feeTypeId');
			var feeTypeId = parseInt(rawId, 10);
			if (isNaN(feeTypeId) || feeTypeId <= 0) {
				return;
			}
			var newRecord = Ext.create('CapsPay.model.setup.FeeTypeGroup', {
				feeTypeGroupId: null,
				feeTypeId: feeTypeId,
				feeType: record.get('feeType') || '',
				description: record.get('description') || '',
				deleted: 0
			});
			subscribedGrid.getStore().add(newRecord);
			availableGrid.getStore().remove(record);
		});

		me.markFormDirty();
	},

	onRemoveFeeTypes: function(btn) {
		var me = this;

		// Check permissions before allowing remove
		if (!Permission.getIsMasterAdmin() && !Permission.isUserAuthorized('CfFee_Group', null)) {
			Helper.showMessage('Access Denied', 'You do not have permission to modify fee type associations.', null, Ext.MessageBox.WARNING);
			return;
		}

		var availableGrid = me.lookupReference('availableFeeTypesGrid');
		var subscribedGrid = me.lookupReference('subscribedFeeTypesGrid');
		var selection = subscribedGrid.getSelection();

		if (selection.length === 0) {
			Helper.showMessage('Information', 'Please select at least one fee type to remove.', null, Ext.MessageBox.INFO);
			return;
		}

		Ext.Array.each(selection, function(record) {
			var rawId = record.get('feeTypeId');
			var feeTypeId = parseInt(rawId, 10);
			if (isNaN(feeTypeId) || feeTypeId <= 0) {
				return;
			}
			var newRecord = Ext.create('CapsPay.model.setup.FeeType', {
				feeTypeId: feeTypeId,
				feeType: record.get('feeType') || '',
				description: record.get('description') || ''
			});
			availableGrid.getStore().add(newRecord);
			subscribedGrid.getStore().remove(record);
		});

		me.markFormDirty();
	},

	onSearchAvailable: function(field, value) {
		var me = this;
		var store = me.lookupReference('availableFeeTypesGrid').getStore();

		store.clearFilter();
		if (value) {
			store.filterBy(function(record) {
				var feeType = record.get('feeType') || '';
				var description = record.get('description') || '';
				value = value.toLowerCase();
				return feeType.toLowerCase().indexOf(value) > -1 ||
				       description.toLowerCase().indexOf(value) > -1;
			});
		}
	},

	onSearchSubscribed: function(field, value) {
		var me = this;
		var store = me.lookupReference('subscribedFeeTypesGrid').getStore();

		store.clearFilter();
		if (value) {
			store.filterBy(function(record) {
				var feeType = record.get('feeType') || '';
				var description = record.get('description') || '';
				value = value.toLowerCase();
				return feeType.toLowerCase().indexOf(value) > -1 ||
				       description.toLowerCase().indexOf(value) > -1;
			});
		}
	},

	markFormDirty: function() {
		var me = this;

		// Only enable save button if user has edit permissions
		if (Permission.getIsMasterAdmin() || Permission.isUserAuthorized('CfFee_Group', null)) {
			var saveBtn = me.lookupReference('saveBtn');
			if (saveBtn) {
				saveBtn.setDisabled(false);
			}
		}
	},

	/**
	 * Validates date range constraints for arrival start and end dates.
	 * Ensures end date is after start date and both dates are in the same calendar year.
	 * @returns {Boolean} True if validation passes, false otherwise
	 */
	validateDateRange: function() {
		var me = this;
		var startDate = me.lookupReference('arrivalStartDateField').getValue();
		var endDate = me.lookupReference('arrivalEndDateField').getValue();

		// Allow save if either date is missing (handled by allowBlank validation)
		if (!startDate || !endDate) {
			return true;
		}

		if (endDate < startDate) {
			Helper.showMessage('Validation Error', 'Arrival End Date must be on or after Arrival Start Date.', null, Ext.MessageBox.ERROR);
			return false;
		}

		if (startDate.getFullYear() !== endDate.getFullYear()) {
			Helper.showMessage('Validation Error', 'Arrival Start Date and End Date must be in the same calendar year.', null, Ext.MessageBox.ERROR);
			return false;
		}

		return true;
	},


	onSaveBtnClick: function() {
		var me = this;

		// Check permissions before allowing save
		if (!Permission.getIsMasterAdmin() && !Permission.isUserAuthorized('CfFee_Group', null)) {
			Helper.showMessage('Access Denied', 'You do not have permission to save fee groups.', null, Ext.MessageBox.WARNING);
			return;
		}

		if (!me.validateDateRange()) {
			return;
		}

		var form = me.lookupReference('feeGroupForm');
		if (!form.isValid()) {
			Helper.showMessage('Validation Error', 'Please fill in all required fields correctly.', null, Ext.MessageBox.ERROR);
			return;
		}

		var values = form.getValues();
		var record = form.getRecord();
		var userId = Helper.getLoginUserId();

		if (!userId) {
			Helper.showMessage('Error', 'Unable to determine user ID. Please log in again.', null, Ext.MessageBox.ERROR);
			return;
		}

		var capAmount = parseFloat(values.capAmount);
		if (isNaN(capAmount)) {
			Helper.showMessage('Validation Error', 'Please enter a valid Fee Cap Amount.', null, Ext.MessageBox.ERROR);
			return;
		}
		capAmount = parseFloat(capAmount.toFixed(2));

		var payload = {
			capAmount: capAmount,
			updateCount: values.updateCount || 0
		};

		var startDateField = me.lookupReference('arrivalStartDateField');
		var endDateField = me.lookupReference('arrivalEndDateField');

		if (startDateField.getValue()) {
			var startDate = startDateField.getValue();
			payload.startDate = startDate.getFullYear() + '-' +
				String(startDate.getMonth() + 1).padStart(2, '0') + '-' +
				String(startDate.getDate()).padStart(2, '0');
		}
		if (endDateField.getValue()) {
			var endDate = endDateField.getValue();
			payload.endDate = endDate.getFullYear() + '-' +
				String(endDate.getMonth() + 1).padStart(2, '0') + '-' +
				String(endDate.getDate()).padStart(2, '0');
		}

		// Only set feePeriodId if there's an ACTIVE record loaded (not after delete)
		// Check both the tracking variable and the record to ensure it's a legitimate update
		if (me.currentFeeGroupId && record) {
			payload.feePeriodId = record.get('feeGroupId') || record.get('feePeriodId');
		}

		var isUpdate = !!payload.feePeriodId;
		var url = isUpdate ? 'feePeriodController/updateFeePeriod' : 'feePeriodController/createFeePeriod';
		var method = isUpdate ? 'PUT' : 'POST';

		// Add audit information
		if (isUpdate) {
			payload.updateUser = userId;
		} else {
			payload.createUser = userId;
		}

		Ext.Ajax.request({
			url: url,
			method: method,
			jsonData: payload,
			success: function(response) {
				var result = Ext.decode(response.responseText);
				if (result.success) {
					Helper.showMessage('Success', result.message || 'Fee Period saved successfully.', null, Ext.MessageBox.INFO);

					var year = (startDateField.getValue() || new Date()).getFullYear();

					form.reset();
					form.loadRecord(Ext.create('CapsPay.model.setup.FeeGroup'));
					me.disableButtonsOnListReload(form);

					var grid = me.lookupReference('feeGroupGrid');
					if (grid) {
						grid.getSelectionModel().deselectAll();
					}

					me.currentFeeGroupId = null;
					me.currentForm = null;

					me.refreshYearComboIfNeeded(year, function() {
						me.loadFeeGroupsForYear(year);
					});
				} else {
					Helper.showMessage('Error', result.message, null, Ext.MessageBox.ERROR);
				}
			},
			failure: function() {
				Helper.showMessage('Error', 'Failed to save fee period', null, Ext.MessageBox.ERROR);
			}
		});
	},

	onClearBtnClick: function() {
		var me = this;
		var form = me.lookupReference('feeGroupForm');
		var grid = me.lookupReference('feeGroupGrid');

		if (form) {
			form.reset();
			form.loadRecord(Ext.create('CapsPay.model.setup.FeeGroup'));
			me.disableButtonsOnListReload(form);
		}

		if (grid) {
			grid.getSelectionModel().deselectAll();
		}

		me.currentFeeGroupId = null;
		me.currentForm = null;
	},

	onDeleteBtnClick: function() {
		var me = this;

		// Check permissions before allowing delete
		if (!Permission.getIsMasterAdmin() && !Permission.isUserAuthorized('CfFee_Group', null)) {
			Helper.showMessage('Access Denied', 'You do not have permission to delete fee groups.', null, Ext.MessageBox.WARNING);
			return;
		}

		var form = me.lookupReference('feeGroupForm');
		var record = form.getRecord();

		if (!record) {
			Helper.showMessage('Information', 'Please select a fee period to delete.', null, Ext.MessageBox.INFO);
			return;
		}

		Ext.MessageBox.confirm('Confirm Delete', 'Are you sure you want to delete this fee period?', function(btn) {
			if (btn === 'yes') {
				var feePeriodId = record.get('feePeriodId') || record.get('feeGroupId');

				if (!feePeriodId) {
					Helper.showMessage('Error', 'Cannot determine fee period ID for deletion.', null, Ext.MessageBox.ERROR);
					return;
				}

				Ext.Ajax.request({
					url: 'feePeriodController/deleteFeePeriod?feePeriodId=' + feePeriodId,
					method: 'DELETE',
					headers: {
						'Accept': 'application/json',
						'Content-Type': 'application/json'
					},
					success: function(response) {
						var result = Ext.decode(response.responseText);

						if (result.success) {
							Helper.showMessage('Success', result.message, null, Ext.MessageBox.INFO);

							form.reset();
							form.loadRecord(Ext.create('CapsPay.model.setup.FeeGroup'));
							me.disableButtonsOnListReload(form);

							var grid = me.lookupReference('feeGroupGrid');
							if (grid) {
								grid.getSelectionModel().deselectAll();
							}

							me.currentFeeGroupId = null;
							me.currentForm = null;

							var yearCombo = me.lookupReference('yearFilterCombo');
							var currentYear = yearCombo ? yearCombo.getValue() : new Date().getFullYear();
							me.loadFeeGroupsForYear(currentYear);
						} else {
							Helper.showMessage('Error', result.message, null, Ext.MessageBox.ERROR);
						}
					},
					failure: function(response) {
						var errorMessage = 'Failed to delete fee period';

						if (response.responseText) {
							try {
								var errorResult = Ext.decode(response.responseText);
								if (errorResult && errorResult.message) {
									errorMessage = errorResult.message;
								}
							} catch (e) {
								// Error parsing response
							}
						}

						if (response.status) {
							errorMessage += ' (HTTP ' + response.status + ': ' + response.statusText + ')';
						}

						Helper.showMessage('Error', errorMessage, null, Ext.MessageBox.ERROR);
					}
				});
			}
		});
	},

	onSubmitFeeTypes: function() {
		var me = this;

		// Check permissions before allowing submit
		if (!Permission.getIsMasterAdmin() && !Permission.isUserAuthorized('CfFee_Group', null)) {
			Helper.showMessage('Access Denied', 'You do not have permission to submit fee type associations.', null, Ext.MessageBox.WARNING);
			return;
		}

		var subscribedStore = this.lookupReference('subscribedFeeTypesGrid').getStore();
		var feeTypeIds = [];

		subscribedStore.each(function(record) {
			var feeTypeId = record.get('feeTypeId');
			if (feeTypeId) {
				feeTypeIds.push(parseInt(feeTypeId, 10));
			}
		});

		var userId = Helper.getLoginUserId();

		if (!userId) {
			Helper.showMessage('Error', 'Unable to determine user ID. Please log in again.', null, Ext.MessageBox.ERROR);
			return;
		}

		var requestPayload = {
			feeTypeIds: feeTypeIds,
			userId: userId
		};

		Ext.MessageBox.show({
			title: 'Submitting Fee Types',
			msg: 'Processing your changes, please wait...',
			progressText: 'Synchronizing...',
			width: 300,
			progress: true,
			closable: false,
			wait: {
				interval: 200
			}
		});

		Ext.defer(function() {
			Ext.Ajax.request({
				url: 'feeTypeGroupController/syncFeeTypeGroups',
				method: 'POST',
				jsonData: requestPayload,
				success: function(response) {
					Ext.MessageBox.hide();
					var result = Ext.decode(response.responseText);

					if (result.success) {
						Helper.showMessage('Success', 'Fee types synchronized successfully.', null, Ext.MessageBox.INFO);
						me.loadSubscribedFeeTypesAutomatically();
						me.loadAvailableFeeTypesAutomatically();
					} else {
						Helper.showMessage('Error', result.message || 'Failed to synchronize fee types.', null, Ext.MessageBox.ERROR);
					}
				},
				failure: function(response) {
					Ext.MessageBox.hide();

					var errorMessage = 'Failed to synchronize fee types.';
					if (response.responseText) {
						try {
							var errorResult = Ext.decode(response.responseText);
							if (errorResult && errorResult.message) {
								errorMessage = errorResult.message;
							}
						} catch (e) {
							// Error parsing response
						}
					}

					Helper.showMessage('Error', errorMessage, null, Ext.MessageBox.ERROR);
				}
			});
		}, 100);
	}
});

