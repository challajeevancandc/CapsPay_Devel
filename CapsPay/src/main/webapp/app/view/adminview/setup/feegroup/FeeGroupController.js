Ext.define('CapsPay.view.adminview.setup.feegroup.FeeGroupController', {
	extend: 'Ext.app.ViewController',
	mixins: ['CapsPay.util.CommonToolbarFunction'],
	alias: 'controller.setup-feegroup-viewctrl',

	afterViewRender: function() {
		var me = this;
		me.loadFeeGroupsForYear(new Date().getFullYear());
		me.loadSubscribedFeeTypesAutomatically();
		me.loadAvailableFeeTypesAutomatically();
	},

	loadSubscribedFeeTypesAutomatically: function() {
		var me = this;
		var subscribedStore = me.lookupReference('subscribedFeeTypesGrid').getStore();

		Ext.Ajax.request({
			url: 'feeTypeGroupController/getFeeTypeGroupList',
			method: 'GET',
			success: function(response) {
				var result = Ext.decode(response.responseText);
				if (result.success) {
					subscribedStore.loadData(result.data);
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
		var availableStore = me.lookupReference('availableFeeTypesGrid').getStore();

		Ext.Ajax.request({
			url: 'feeTypeGroupController/getFeesNotAssociatedToFeeTypeGroup',
			method: 'GET',
			success: function(response) {
				var result = Ext.decode(response.responseText);
				if (result.success) {
					availableStore.loadData(result.data);
				} else {
					Helper.showMessage('Error', result.message, null, Ext.MessageBox.ERROR);
				}
			},
			failure: function(response) {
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
		var store = me.getStore('setupFeeGroupList');


		store.load({
			params: {
				year: year
			},
			callback: function(records, operation, success) {
				if (!success) {
					Helper.showMessage('Error', 'Failed to load fee periods', null, Ext.MessageBox.ERROR);
				}
			}
		});


		store.clearFilter();
		store.filter('year', year);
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


		var isUpdate = payload.feePeriodId ? true : false;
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
					me.loadFeeGroupsForYear(new Date().getFullYear());
					if (result.data) {
						form.loadRecord(Ext.create('CapsPay.model.setup.FeeGroup', result.data));
					}
				} else {
					Helper.showMessage('Error', result.message, null, Ext.MessageBox.ERROR);
				}
			},
			failure: function(response) {
				Helper.showMessage('Error', 'Failed to save fee period', null, Ext.MessageBox.ERROR);
			}
		});


		Helper.showMessage('Success', 'Fee Period saved successfully (Mock mode).', null, Ext.MessageBox.INFO);
		console.log('Mock Save - Fee Period Payload:', payload);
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


				Helper.showMessage('Success', 'Fee Period deleted successfully (Mock mode).', null, Ext.MessageBox.INFO);
				console.log('Mock Delete - Fee Period ID:', feePeriodId);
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
	}
});
