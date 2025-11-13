Ext.define('CapsPay.view.adminview.setup.feegroup.FeeGroupController', {
	extend: 'Ext.app.ViewController',
	mixins: ['CapsPay.util.CommonToolbarFunction'],
	alias: 'controller.setup-feegroup-viewctrl',

	init: function() {
		var me = this;
		console.log('FeeGroupController -> init called');

		// Listen for when the view becomes active (tab switch or navigation)
		me.getView().on({
			activate: me.onViewActivate,
			scope: me
		});
	},

	onViewActivate: function() {
		var me = this;
		console.log('FeeGroupController -> View activated, refreshing data');

		// Reload data when view becomes active
		var yearCombo = me.lookupReference('yearFilterCombo');
		var currentYear = yearCombo ? yearCombo.getValue() : new Date().getFullYear();

		me.loadFeeGroupsForYear(currentYear);

		// Reload fee types
		Ext.defer(function() {
			me.loadSubscribedFeeTypesAutomatically();
			me.loadAvailableFeeTypesAutomatically();
		}, 500, me);
	},

	afterViewRender: function() {
		var me = this;
		console.log('FeeGroupController -> afterViewRender started - Loading initial data');

		// Always load fresh data when the view is rendered
		var currentYear = new Date().getFullYear();
		me.loadFeeGroupsForYear(currentYear);

		// Defer loading fee types to ensure grids are fully rendered and backend is ready
		Ext.defer(function() {
			console.log('FeeGroupController -> Loading fee types automatically');
			me.loadSubscribedFeeTypesAutomatically();
			me.loadAvailableFeeTypesAutomatically();
		}, 1000, me);
	},

	loadSubscribedFeeTypesAutomatically: function() {
		var me = this;
		console.log('FeeGroupController -> loadSubscribedFeeTypesAutomatically called');

		var subscribedGrid = me.lookupReference('subscribedFeeTypesGrid');
		if (!subscribedGrid) {
			console.error('subscribedFeeTypesGrid reference not found!');
			return;
		}

		var subscribedStore = subscribedGrid.getStore();
		console.log('Subscribed store found:', subscribedStore);

		Ext.Ajax.request({
			url: 'feeTypeGroupController/getFeeTypeGroupList',
			method: 'GET',
			params: {
				_dc: new Date().getTime() // Cache buster to ensure fresh data
			},
			success: function(response) {
				console.log('Subscribed fee types response received');
				var result = Ext.decode(response.responseText);
				console.log('Subscribed fee types result:', result);

				if (result.success) {
					var rawData = result.data || [];
					console.log('Raw subscribed data count:', rawData.length);

					// Enhanced mapping to handle different backend response structures
					var mappedData = rawData.map(function(item) {
						// Try to get feeType and description from various possible sources
						var feeTypeValue = item.feeType || (item.feeTypeObj ? item.feeTypeObj.feeType : null) || 'Fee Type ' + item.feeTypeId;
						var descriptionValue = item.description || (item.feeTypeObj ? item.feeTypeObj.description : null) || '';

						return {
							feeTypeGroupId: item.feeTypeGroupId,
							feeTypeId: item.feeTypeId,
							feeType: feeTypeValue,
							description: descriptionValue
						};
					});
					console.log('Mapped subscribed data:', mappedData);
					subscribedStore.loadData(mappedData);
					console.log('Subscribed store loaded with', subscribedStore.getCount(), 'records');
				} else {
					console.error('Subscribed fee types error:', result.message);
					Helper.showMessage('Error', result.message, null, Ext.MessageBox.ERROR);
				}
			},
			failure: function(response) {
				console.error('Subscribed fee types request failed:', response);
				Helper.showMessage('Error', 'Failed to load subscribed fee types', null, Ext.MessageBox.ERROR);
			}
		});
	},

	loadAvailableFeeTypesAutomatically: function() {
		var me = this;
		console.log('FeeGroupController -> loadAvailableFeeTypesAutomatically called');

		var availableGrid = me.lookupReference('availableFeeTypesGrid');
		if (!availableGrid) {
			console.error('availableFeeTypesGrid reference not found!');
			return;
		}

		var availableStore = availableGrid.getStore();
		console.log('Available store found:', availableStore);

		Ext.Ajax.request({
			url: 'feeTypeGroupController/getFeesNotAssociatedToFeeTypeGroup',
			method: 'GET',
			params: {
				_dc: new Date().getTime() // Cache buster to ensure fresh data
			},
			success: function(response) {
				console.log('Available fee types response received');
				var result = Ext.decode(response.responseText);
				console.log('Available fee types result:', result);

				if (result.success) {
					var rawData = result.data || [];
					console.log('Raw available data count:', rawData.length);

					// Enhanced mapping to handle different backend response structures
					var mappedData = rawData.map(function(item) {
						// Try to get feeType and description from various possible sources
						var feeTypeValue = item.feeType || (item.feeTypeObj ? item.feeTypeObj.feeType : null) || 'Fee Type ' + item.feeTypeId;
						var descriptionValue = item.description || (item.feeTypeObj ? item.feeTypeObj.description : null) || '';

						return {
							feeTypeId: item.feeTypeId,
							feeType: feeTypeValue,
							description: descriptionValue
						};
					});
					console.log('Mapped available data:', mappedData);
					availableStore.loadData(mappedData);
					console.log('Available store loaded with', availableStore.getCount(), 'records');
				} else {
					console.error('Available fee types error:', result.message);
					Helper.showMessage('Error', result.message, null, Ext.MessageBox.ERROR);
				}
			},
			failure: function(response) {
				console.error('Available fee types request failed:', response);
				Helper.showMessage('Error', 'Failed to load available fee types', null, Ext.MessageBox.ERROR);
			}
		});
	},

	onYearChange: function(combo, newValue, oldValue) {
		var me = this;
		if (newValue) {
			me.loadFeeGroupsForYear(newValue);
		}
	},

	loadFeeGroupsForYear: function(year) {
		var me = this;
		console.log('FeeGroupController -> loadFeeGroupsForYear:', year);
		var store = me.getStore('setupFeeGroupList');

		Ext.Ajax.request({
			url: 'feePeriodController/getFeePeriodList',
			method: 'GET',
			params: {
				year: year,
				_dc: new Date().getTime() // Cache buster to ensure fresh data
			},
			success: function(response) {
				console.log('Fee periods response received');
				var result = Ext.decode(response.responseText);
				console.log('Fee periods result:', result);

				if (result.success) {
					var rawData = result.data || [];
					console.log('Raw fee periods count:', rawData.length);

					// Map backend fields to frontend model
					var mappedData = rawData.map(function(item) {
						console.log('Processing item:', item);

						// Parse dates - try multiple formats
						var parseDate = function(dateValue) {
							if (!dateValue) return null;
							if (dateValue instanceof Date) return dateValue;

							// Try different date formats
							var formats = ['c', 'Y-m-d', 'Y-m-d H:i:s', 'Y-m-d\\TH:i:s', 'Y-m-d\\TH:i:s.u'];
							for (var i = 0; i < formats.length; i++) {
								var parsed = Ext.Date.parse(dateValue, formats[i]);
								if (parsed) {
									console.log('Date parsed successfully with format:', formats[i], 'Value:', dateValue, 'Result:', parsed);
									return parsed;
								}
							}
							console.warn('Could not parse date:', dateValue);
							return null;
						};

						var startDateParsed = parseDate(item.startDate);
						var endDateParsed = parseDate(item.endDate);
						var capAmountParsed = item.capAmount != null ? parseFloat(item.capAmount) : null;

						console.log('Start date:', item.startDate, '-> parsed:', startDateParsed);
						console.log('End date:', item.endDate, '-> parsed:', endDateParsed);
						console.log('Cap amount:', item.capAmount, '-> parsed:', capAmountParsed);

						return {
							feeGroupId: item.feePeriodId,
							feePeriodId: item.feePeriodId,
							arrivalStartDate: startDateParsed,
							arrivalEndDate: endDateParsed,
							startDate: startDateParsed,
							endDate: endDateParsed,
							capAmount: capAmountParsed,
							updateCount: item.updateCount,
							deleted: item.deleted || item.isDeleted,
							createDatetime: parseDate(item.createDatetime || item.createdOn),
							updateDatetime: parseDate(item.updateDatetime || item.updatedOn)
						};
					});
					console.log('Mapped fee periods:', mappedData);
					store.loadData(mappedData);
					console.log('Fee periods store loaded with', store.getCount(), 'records');
				} else {
					console.error('Fee periods error:', result.message);
					Helper.showMessage('Error', result.message, null, Ext.MessageBox.ERROR);
				}
			},
			failure: function(response) {
				console.error('Fee periods request failed:', response);
				Helper.showMessage('Error', 'Failed to load fee periods', null, Ext.MessageBox.ERROR);
			}
		});
	},

	onGridRecordSelect: function(view, selectedRecord, item, index, event) {
		if (selectedRecord != undefined) {
			var me = this;
			me.currentFeeGroupId = selectedRecord.get('feeGroupId');
			me.currentForm = this.lookupReference('feeGroupForm');
			me.currentForm.loadRecord(selectedRecord);
			me.loadFeeTypeGroups(selectedRecord.get('feeGroupId'));
			me.enableButtonsOnRecordSelection(this.currentForm);
		}
	},

	loadFeeTypeGroups: function(feeGroupId) {
		var me = this;
		me.loadSubscribedFeeTypesAutomatically();
		me.loadAvailableFeeTypesAutomatically();
	},

	onAddFeeTypes: function(btn) {
		var me = this;
		var availableGrid = me.lookupReference('availableFeeTypesGrid');
		var subscribedGrid = me.lookupReference('subscribedFeeTypesGrid');
		var selection = availableGrid.getSelection();

		if (selection.length === 0) {
			Helper.showMessage('Information', 'Please select at least one fee type to add.', null, Ext.MessageBox.INFO);
			return;
		}

		Ext.Array.each(selection, function(record) {
			subscribedGrid.getStore().add(record.copy());
			availableGrid.getStore().remove(record);
		});

		me.markFormDirty();
	},

	onRemoveFeeTypes: function(btn) {
		var me = this;
		var availableGrid = me.lookupReference('availableFeeTypesGrid');
		var subscribedGrid = me.lookupReference('subscribedFeeTypesGrid');
		var selection = subscribedGrid.getSelection();

		if (selection.length === 0) {
			Helper.showMessage('Information', 'Please select at least one fee type to remove.', null, Ext.MessageBox.INFO);
			return;
		}

		Ext.Array.each(selection, function(record) {
			availableGrid.getStore().add(record.copy());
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
		var saveBtn = me.lookupReference('saveBtn');
		if (saveBtn) {
			saveBtn.setDisabled(false);
		}
	},

	validateDateRange: function() {
		var me = this;
		var startDate = me.lookupReference('arrivalStartDateField').getValue();
		var endDate = me.lookupReference('arrivalEndDateField').getValue();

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

		var payload = {
			capAmount: values.capAmount,
			updateCount: values.updateCount || 0
		};

		var startDateField = me.lookupReference('arrivalStartDateField');
		var endDateField = me.lookupReference('arrivalEndDateField');

		if (startDateField.getValue()) {
			payload.startDate = Ext.Date.format(startDateField.getValue(), 'Y-m-d');
		}
		if (endDateField.getValue()) {
			payload.endDate = Ext.Date.format(endDateField.getValue(), 'Y-m-d');
		}
		if (values.feeGroupId || record) {
			payload.feePeriodId = values.feeGroupId || record.get('feeGroupId');
		}

		var isUpdate = !!payload.feePeriodId;
		var url = isUpdate ? 'feePeriodController/updateFeePeriod' : 'feePeriodController/createFeePeriod';
		var method = isUpdate ? 'PUT' : 'POST';

		Ext.Ajax.request({
			url: url,
			method: method,
			jsonData: payload,
			success: function(response) {
				var result = Ext.decode(response.responseText);
				if (result.success) {
					Helper.showMessage('Success', result.message || 'Fee Period saved successfully.', null, Ext.MessageBox.INFO);
					// map backend response to model data structure
					var data = result.data || {};
					var mapped = {
						feeGroupId: data.feePeriodId,
						feePeriodId: data.feePeriodId,
						startDate: data.startDate,
						endDate: data.endDate,
						arrivalStartDate: data.startDate,
						arrivalEndDate: data.endDate,
						capAmount: data.capAmount,
						updateCount: data.updateCount,
						createDatetime: data.createdOn,
						updateDatetime: data.updatedOn
					};
					// Reload store and select updated/created record
					var year = (startDateField.getValue() || new Date()).getFullYear();
					me.loadFeeGroupsForYear(year);
					// defer selection after load
					Ext.defer(function(){
						var grid = me.lookupReference('feeGroupGrid');
						var s = grid.getStore();
						var rec = s.findRecord('feeGroupId', mapped.feeGroupId, 0, false, true, true);
						if (rec) { grid.getSelectionModel().select(rec); form.loadRecord(rec); }
					}, 500);
				} else {
					Helper.showMessage('Error', result.message, null, Ext.MessageBox.ERROR);
				}
			},
			failure: function() {
				Helper.showMessage('Error', 'Failed to save fee period', null, Ext.MessageBox.ERROR);
			}
		});
	},

	onDeleteBtnClick: function() {
		var me = this;
		var form = me.lookupReference('feeGroupForm');
		var record = form.getRecord();

		if (!record) {
			Helper.showMessage('Information', 'Please select a fee period to delete.', null, Ext.MessageBox.INFO);
			return;
		}

		Ext.MessageBox.confirm('Confirm Delete', 'Are you sure you want to delete this fee period?', function(btn) {
			if (btn === 'yes') {
				var feePeriodId = record.get('feeGroupId');


				Ext.Ajax.request({
					url: 'feePeriodController/deleteFeePeriod',
					method: 'DELETE',
					params: {
						feePeriodId: feePeriodId
					},
					success: function(response) {
						var result = Ext.decode(response.responseText);
						if (result.success) {
							Helper.showMessage('Success', result.message, null, Ext.MessageBox.INFO);
							me.loadFeeGroupsForYear(new Date().getFullYear());
							form.reset();
						} else {
							Helper.showMessage('Error', result.message, null, Ext.MessageBox.ERROR);
						}
					},
					failure: function(response) {
						Helper.showMessage('Error', 'Failed to delete fee period', null, Ext.MessageBox.ERROR);
					}
				});
			}
		});
	},

	onSubmitFeeTypes: function() {
		var me = this;

		var subscribedStore = me.lookupReference('subscribedFeeTypesGrid').getStore();
		var feeTypeIds = [];
		subscribedStore.each(function(record) {
			feeTypeIds.push(record.get('feeTypeId'));
		});

		if (feeTypeIds.length === 0) {
			Helper.showMessage('Information', 'No fee types to submit.', null, Ext.MessageBox.INFO);
			return;
		}

		Ext.MessageBox.confirm('Confirm', 'Are you sure you want to synchronize fee types?', function(btn) {
			if (btn === 'yes') {
				Ext.Ajax.request({
					url: 'feeTypeGroupController/syncFeeTypeGroups',
					method: 'POST',
					jsonData: feeTypeIds,
					success: function(response) {
						var result = Ext.decode(response.responseText);
						if (result.success) {
							Helper.showMessage('Success', 'Fee types synchronized successfully.', null, Ext.MessageBox.INFO);
							me.loadSubscribedFeeTypesAutomatically();
							me.loadAvailableFeeTypesAutomatically();
						} else {
							Helper.showMessage('Error', result.message, null, Ext.MessageBox.ERROR);
						}
					},
					failure: function(response) {
						Helper.showMessage('Error', 'Failed to synchronize fee types.', null, Ext.MessageBox.ERROR);
					}
				});
			}
		});
	},

	syncFeeTypeGroups: function(feeTypeIds) {
		var me = this;

		Ext.Ajax.request({
			url: 'feeTypeGroupController/syncFeeTypeGroups',
			method: 'POST',
			jsonData: feeTypeIds,
			success: function(response) {
				var result = Ext.decode(response.responseText);
				if (result.success) {
					console.log('Fee Type Groups synchronized successfully');
					me.loadSubscribedFeeTypesAutomatically();
					me.loadAvailableFeeTypesAutomatically();
				} else {
					Helper.showMessage('Warning', 'Fee period saved but fee types sync failed: ' + result.message, null, Ext.MessageBox.WARNING);
				}
			},
			failure: function(response) {
				Helper.showMessage('Warning', 'Fee period saved but fee types sync failed', null, Ext.MessageBox.WARNING);
			}
		});
	},

	onRefreshBtnClick: function(btn) {
		var me = this;
		console.log('FeeGroupController -> onRefreshBtnClick called');

		// Get the current year from the filter combo
		var yearCombo = me.lookupReference('yearFilterCombo');
		var currentYear = yearCombo ? yearCombo.getValue() : new Date().getFullYear();

		// Clear and reset the form
		var form = me.lookupReference('feeGroupForm');
		if (form) {
			form.reset();
		}

		// Disable form buttons (delete, duplicate, copy)
		me.disableButtonsOnListReload(form);

		// Clear the fee type grids
		var subscribedGrid = me.lookupReference('subscribedFeeTypesGrid');
		var availableGrid = me.lookupReference('availableFeeTypesGrid');

		if (subscribedGrid && subscribedGrid.getStore()) {
			subscribedGrid.getStore().removeAll();
		}
		if (availableGrid && availableGrid.getStore()) {
			availableGrid.getStore().removeAll();
		}

		// Reload the fee groups for the current year
		me.loadFeeGroupsForYear(currentYear);

		// Reload fee types
		me.loadSubscribedFeeTypesAutomatically();
		me.loadAvailableFeeTypesAutomatically();

		console.log('FeeGroupController -> Refresh completed');
	}
});
