Ext.define('CapsPay.view.adminview.setup.feegroup.FeeGroupController', {
	extend: 'Ext.app.ViewController',
	mixins: ['CapsPay.util.CommonToolbarFunction'],
	alias: 'controller.setup-feegroup-viewctrl',

	debugEnabled: true, // flag to enable extra diagnostics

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

		// Don't reload fee types on view activate to preserve user changes in the tables
		// Fee types are loaded once on initial render via afterViewRender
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

	onRefreshFeeGroupGrid: function() {
		var me = this;
		console.log('FeeGroupController -> Refresh button clicked - Loading fresh data from backend');

		var yearCombo = me.lookupReference('yearFilterCombo');
		var currentYear = yearCombo ? yearCombo.getValue() : new Date().getFullYear();

		console.log('Refreshing fee groups for year:', currentYear);
		me.loadFeeGroupsForYear(currentYear);
	},

	onRefreshBtnClick: function() {
		var me = this;
		console.log('FeeGroupController -> onRefreshBtnClick (from CustomForm) - Refreshing Fee Group grid');
		me.onRefreshFeeGroupGrid();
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

		// First, get the list of fee type group IDs (subscribed fee types)
		Ext.Ajax.request({
			url: 'feeTypeGroupController/getFeeTypeGroupList',
			method: 'GET',
			params: {
				_dc: new Date().getTime()
			},
			success: function(response) {
				console.log('Subscribed fee types response received');
				var result = Ext.decode(response.responseText);
				console.log('Subscribed fee types result:', result);

				if (result.success) {
					var rawData = result.data || [];
					console.log('Raw subscribed data count:', rawData.length);

					if (rawData.length === 0) {
						subscribedStore.loadData([]);
						console.log('No subscribed fee types found');
						return;
					}

					// Now we need to get the details (feeType name and description) for each feeTypeId
					// We'll load all fee types and then filter by the subscribed IDs
					Ext.Ajax.request({
						url: 'feeTypeController/getFeeTypeList',
						method: 'GET',
						params: {
							page: 0,
							startIndex: 0,
							pageSize: 1000,
							sortColumn: 'feeTypeId',
							sortDirection: 'ASC',
							filter: '',
							_dc: new Date().getTime()
						},
						success: function(detailsResponse) {
							var detailsResult = Ext.decode(detailsResponse.responseText);
							console.log('Fee types details result:', detailsResult);

							if (detailsResult.success && detailsResult.data) {
								var allFeeTypes = detailsResult.data;

								// Create a map of feeTypeId -> fee type details
								var feeTypeMap = {};
								allFeeTypes.forEach(function(feeType) {
									feeTypeMap[feeType.feeTypeId] = {
										feeType: feeType.feeType,
										description: feeType.description
									};
								});

								// Map the subscribed data with the fee type details
								var mappedData = rawData.map(function(item) {
									var feeTypeDetails = feeTypeMap[item.feeTypeId] || {};

									return {
										feeTypeGroupId: item.feeTypeGroupId,
										feeTypeId: item.feeTypeId,
										feeType: feeTypeDetails.feeType || '', // removed placeholder mock label
										description: feeTypeDetails.description || ''
									};
								});

								console.log('Mapped subscribed data with details:', mappedData);
								subscribedStore.loadData(mappedData);
								console.log('Subscribed store loaded with', subscribedStore.getCount(), 'records');
							} else {
								console.error('Failed to get fee type details');
								// Load without details
								var mappedData = rawData.map(function(item) {
									return {
										feeTypeGroupId: item.feeTypeGroupId,
										feeTypeId: item.feeTypeId,
										feeType: '', // leave blank instead of mock
										description: ''
									};
								});
								subscribedStore.loadData(mappedData);
							}
						},
						failure: function(response) {
							console.error('Failed to load fee type details:', response);
							// Load without details
							var mappedData = rawData.map(function(item) {
								return {
									feeTypeGroupId: item.feeTypeGroupId,
									feeTypeId: item.feeTypeId,
									feeType: '',
									description: ''
								};
							});
							subscribedStore.loadData(mappedData);
						}
					});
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

					var parseDate = function(dateValue) {
						if (!dateValue) return null;
						if (dateValue instanceof Date) return dateValue;

						// Check if it's a simple date string (Y-m-d format)
						var simpleDateMatch = /^(\d{4})-(\d{2})-(\d{2})$/.test(dateValue);
						if (simpleDateMatch) {
							// Parse manually to avoid timezone issues
							var parts = dateValue.split('-');
							var year = parseInt(parts[0], 10);
							var month = parseInt(parts[1], 10) - 1; // Month is 0-indexed
							var day = parseInt(parts[2], 10);
							return new Date(year, month, day);
						}

						// For other formats, try ExtJS parsing
						var formats = ['c', 'Y-m-d H:i:s', 'Y-m-d\\TH:i:s', 'Y-m-d\\TH:i:s.u'];
						for (var i = 0; i < formats.length; i++) {
							var parsed = Ext.Date.parse(dateValue, formats[i]);
							if (parsed) { return parsed; }
						}
						return null;
					};

					var mappedData = rawData.map(function(item) {
						return {
							feeGroupId: item.feePeriodId,
							feePeriodId: item.feePeriodId,
							arrivalStartDate: parseDate(item.startDate),
							arrivalEndDate: parseDate(item.endDate),
							startDate: parseDate(item.startDate),
							endDate: parseDate(item.endDate),
							capAmount: item.capAmount != null ? parseFloat(item.capAmount) : null,
							updateCount: item.updateCount,
							deleted: item.deleted || item.isDeleted,
							createDatetime: parseDate(item.createDatetime),
							updateDatetime: parseDate(item.updateDatetime)
						};
					});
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
			// No longer loading fee types on record selection
			me.enableButtonsOnRecordSelection(this.currentForm);
		}
	},


	onAddFeeTypes: function(btn) {
		var me = this;
		var availableGrid = me.lookupReference('availableFeeTypesGrid');
		var subscribedGrid = me.lookupReference('subscribedFeeTypesGrid');
		var selection = availableGrid.getSelection();

		console.log('=== ADD FEE TYPES - START ===');
		console.log('Selected records:', selection.length);

		if (selection.length === 0) {
			Helper.showMessage('Information', 'Please select at least one fee type to add.', null, Ext.MessageBox.INFO);
			return;
		}

		Ext.Array.each(selection, function(record) {
			var rawId = record.get('feeTypeId');
			var feeTypeId = parseInt(rawId, 10);
			if (isNaN(feeTypeId) || feeTypeId <= 0) {
				console.warn('[AddFeeTypes] Skipping invalid feeTypeId value:', rawId);
				return; // skip invalid id
			}
			var newRecord = Ext.create('CapsPay.model.setup.FeeTypeGroup', {
				feeTypeGroupId: null,
				feeTypeId: feeTypeId,
				feeType: record.get('feeType') || '',
				description: record.get('description') || '',
				deleted: 0
			});
			if (this.debugEnabled) {
				console.log('[AddFeeTypes] Added subscribed record:', newRecord.getData());
			}
			subscribedGrid.getStore().add(newRecord);
			availableGrid.getStore().remove(record);
		});

		console.log('Total subscribed after add:', subscribedGrid.getStore().getCount());
		console.log('=== ADD FEE TYPES - COMPLETE ===');
		me.markFormDirty();
	},

	onRemoveFeeTypes: function(btn) {
		var me = this;
		var availableGrid = me.lookupReference('availableFeeTypesGrid');
		var subscribedGrid = me.lookupReference('subscribedFeeTypesGrid');
		var selection = subscribedGrid.getSelection();

		console.log('=== REMOVE FEE TYPES - START ===');
		console.log('Selected records:', selection.length);

		if (selection.length === 0) {
			Helper.showMessage('Information', 'Please select at least one fee type to remove.', null, Ext.MessageBox.INFO);
			return;
		}

		Ext.Array.each(selection, function(record) {
			var rawId = record.get('feeTypeId');
			var feeTypeId = parseInt(rawId, 10);
			if (isNaN(feeTypeId) || feeTypeId <= 0) {
				console.warn('[RemoveFeeTypes] Skipping invalid feeTypeId value:', rawId);
				return;
			}
			var newRecord = Ext.create('CapsPay.model.setup.FeeType', {
				feeTypeId: feeTypeId,
				feeType: record.get('feeType') || '',
				description: record.get('description') || ''
			});
			if (this.debugEnabled) {
				console.log('[RemoveFeeTypes] Returned available record:', newRecord.getData());
			}
			availableGrid.getStore().add(newRecord);
			subscribedGrid.getStore().remove(record);
		});

		console.log('Total subscribed after remove:', subscribedGrid.getStore().getCount());
		console.log('=== REMOVE FEE TYPES - COMPLETE ===');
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

		// Parse and format capAmount to ensure 2 decimal precision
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
			// Format date manually to avoid timezone issues
			payload.startDate = startDate.getFullYear() + '-' +
				String(startDate.getMonth() + 1).padStart(2, '0') + '-' +
				String(startDate.getDate()).padStart(2, '0');
		}
		if (endDateField.getValue()) {
			var endDate = endDateField.getValue();
			// Format date manually to avoid timezone issues
			payload.endDate = endDate.getFullYear() + '-' +
				String(endDate.getMonth() + 1).padStart(2, '0') + '-' +
				String(endDate.getDate()).padStart(2, '0');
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
						createDatetime: data.createDatetime,
						updateDatetime: data.updateDatetime
					};
					var year = (startDateField.getValue() || new Date()).getFullYear();
					me.loadFeeGroupsForYear(year);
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
		var subscribedStore = this.lookupReference('subscribedFeeTypesGrid').getStore();
		var feeTypeIds = []; var invalidRows = [];
		subscribedStore.each(function(record){ var rawId = record.get('feeTypeId'); var id = parseInt(rawId,10); if(!isNaN(id)&&id>0){ feeTypeIds.push(id);} else { invalidRows.push(rawId);} });
		if (invalidRows.length){ Helper.showMessage('Error','Invalid fee type IDs detected: '+invalidRows.join(', '), null, Ext.MessageBox.ERROR); return; }
		if (!feeTypeIds.length){ Helper.showMessage('Information','No fee types to submit.', null, Ext.MessageBox.INFO); return; }

		// Preflight validation
		me.preflightFeeTypeIds(feeTypeIds, function(validIds, invalidIds){
			if (invalidIds.length){
				Helper.showMessage('Warning','Some selected Fee Type IDs are invalid/inactive and will be excluded: '+invalidIds.join(', '), null, Ext.MessageBox.WARNING);
			}
			if (!validIds.length){ Helper.showMessage('Error','All selected Fee Type IDs are invalid/inactive. Aborting sync.', null, Ext.MessageBox.ERROR); return; }

			// Execute synchronization directly without confirmation
			Ext.Ajax.request({
				url:'feeTypeGroupController/syncFeeTypeGroups', method:'POST', jsonData: validIds,
				success: function(response){
					var result = Ext.decode(response.responseText); var data = result.data || [];
					if (result.success){
						Helper.showMessage('Success','Fee types synchronized successfully.', null, Ext.MessageBox.INFO);
						me.loadSubscribedFeeTypesAutomatically(); me.loadAvailableFeeTypesAutomatically();
						if (data.length === 0 && validIds.length > 0){ me.extendedZeroResultDiagnosis(validIds); }
					} else {
						Helper.showMessage('Error', result.message, null, Ext.MessageBox.ERROR);
					}
				},
				failure: function(resp){ Helper.showMessage('Error','Failed to synchronize fee types.', null, Ext.MessageBox.ERROR); }
			});
		});
	},

	diagnoseSynchronization: function() {
		var me = this;
		console.log('=== DIAGNOSE SYNC - START ===');
		var subscribedStore = me.lookupReference('subscribedFeeTypesGrid') && me.lookupReference('subscribedFeeTypesGrid').getStore();
		if (!subscribedStore) { console.warn('[Diagnose] subscribed store missing'); return; }
		var expectedIds = [];
		subscribedStore.each(function(r){ var id = parseInt(r.get('feeTypeId'),10); if(!isNaN(id)&&id>0) expectedIds.push(id);});
		console.log('[Diagnose] Expected feeTypeIds from UI:', expectedIds);
		// Step 1: Fetch existing groups
		Ext.Ajax.request({
			url: 'feeTypeGroupController/getFeeTypeGroupList', method: 'GET', params:{ _dc: Date.now() },
			success: function(resp){
				var result = Ext.decode(resp.responseText)||{}; console.log('[Diagnose] Raw groups response:', result);
				var groups = result.success && Array.isArray(result.data)? result.data : [];
				var currentIds = groups.map(function(g){return g.feeTypeId;});
				console.log('[Diagnose] Current persisted feeTypeIds:', currentIds);
				var expectedSet = new Set(expectedIds); var currentSet = new Set(currentIds);
				var missing = expectedIds.filter(function(id){return !currentSet.has(id);});
				var extra = currentIds.filter(function(id){return !expectedSet.has(id);});
				console.log('[Diagnose] Missing (expected not persisted):', missing);
				console.log('[Diagnose] Extra (persisted not expected):', extra);
				// Step 2: Check availability list (fees not associated) to see if missing IDs appear there
				Ext.Ajax.request({
					url: 'feeTypeGroupController/getFeesNotAssociatedToFeeTypeGroup', method:'GET', params:{ _dc: Date.now() },
					success: function(aResp){
						var aRes = Ext.decode(aResp.responseText)||{}; var avail = aRes.success && Array.isArray(aRes.data)? aRes.data: [];
						var availIds = avail.map(function(a){ return a.feeTypeId; });
						var missingButAvailable = missing.filter(function(id){ return availIds.indexOf(id) !== -1; });
						console.log('[Diagnose] Missing IDs that appear in available list (treated as ungrouped):', missingButAvailable);
						// Step 3: Fetch master fee types list to validate existence
						Ext.Ajax.request({
							url: 'feeTypeController/getFeeTypeList', method:'GET', params:{page:0,startIndex:0,pageSize:1000,sortColumn:'feeTypeId',sortDirection:'ASC',filter:'', _dc: Date.now()},
							success: function(mResp){
								var mRes = Ext.decode(mResp.responseText)||{}; var master = mRes.success && Array.isArray(mRes.data)? mRes.data: [];
								var masterSet = new Set(master.map(function(m){return m.feeTypeId;}));
								var missingNotInMaster = missing.filter(function(id){return !masterSet.has(id);});
								console.log('[Diagnose] Missing IDs NOT found in master fee type list (possibly inactive/deleted):', missingNotInMaster);
								var summary = [];
								summary.push('Expected: '+expectedIds.length+' | Persisted: '+currentIds.length);
								if (missing.length) summary.push('Missing: '+missing.join(','));
								if (extra.length) summary.push('Extra: '+extra.join(','));
								if (missingNotInMaster.length) summary.push('Missing not in master (inactive/deleted?): '+missingNotInMaster.join(','));
								if (missingButAvailable.length) summary.push('Missing but in available (treated as ungrouped): '+missingButAvailable.join(','));
								var msg = 'Diagnosis Complete:\n'+summary.join('\n');
								Helper.showMessage('Synchronization Diagnosis', msg, null, Ext.MessageBox.INFO);
							},
							failure: function(){ console.warn('[Diagnose] Master fee type list fetch failed'); }
						});
					},
					failure: function(){ console.warn('[Diagnose] Available list fetch failed'); }
				});
			},
			failure: function(){ console.warn('[Diagnose] Group list fetch failed'); }
		});
	},

	/**
	 * Preflight validation: ensure selected feeTypeIds exist in master fee type list before sync.
	 * Calls callback(validIds, invalidIds) when done.
	 */
	preflightFeeTypeIds: function(feeTypeIds, callback) {
		var me = this;
		if (!feeTypeIds || !feeTypeIds.length) { callback([], []); return; }
		Ext.Ajax.request({
			url: 'feeTypeController/getFeeTypeList', method: 'GET',
			params: { page: 0, startIndex: 0, pageSize: 2000, sortColumn: 'feeTypeId', sortDirection: 'ASC', filter: '', _dc: Date.now() },
			success: function(resp) {
				var result = Ext.decode(resp.responseText) || {};
				var master = result.success && Array.isArray(result.data) ? result.data : [];
				var masterSet = new Set(master.map(function(m){return m.feeTypeId;}));
				var valid = feeTypeIds.filter(function(id){ return masterSet.has(id); });
				var invalid = feeTypeIds.filter(function(id){ return !masterSet.has(id); });
				callback(valid, invalid);
			},
			failure: function(){ callback([], feeTypeIds.slice()); }
		});
	},

	/**
	 * Extended post-sync diagnosis invoked when backend returns zero groups but we sent >0 IDs.
	 */
	extendedZeroResultDiagnosis: function(originalIds) {
		var me = this;
		console.warn('[ExtendedDiagnosis] Starting deep dive for zero sync result. Payload size:', originalIds.length);
		// Step 1: Re-fetch groups (active)
		Ext.Ajax.request({
			url: 'feeTypeGroupController/getFeeTypeGroupList', method:'GET', params:{ _dc: Date.now() },
			success: function(gResp){
				var gRes = Ext.decode(gResp.responseText)||{};
				var groups = gRes.success && Array.isArray(gRes.data)? gRes.data: [];
				console.log('[ExtendedDiagnosis] Active groups returned:', groups.length);
				// Step 2: Fetch unassociated list
				Ext.Ajax.request({
					url:'feeTypeGroupController/getFeesNotAssociatedToFeeTypeGroup', method:'GET', params:{ _dc: Date.now() },
					success: function(aResp){
						var aRes = Ext.decode(aResp.responseText)||{}; var available = aRes.success && Array.isArray(aRes.data)? aRes.data: [];
						var availableIds = new Set(available.map(function(a){return a.feeTypeId;}));
						var inAvailable = originalIds.filter(function(id){return availableIds.has(id);});
						// Step 3: Master list validation
						Ext.Ajax.request({
							url:'feeTypeController/getFeeTypeList', method:'GET', params:{ page:0,startIndex:0,pageSize:2000,sortColumn:'feeTypeId',sortDirection:'ASC',filter:'', _dc: Date.now() },
							success: function(mResp){
								var mRes = Ext.decode(mResp.responseText)||{}; var master = mRes.success && Array.isArray(mRes.data)? mRes.data: [];
								var masterSet = new Set(master.map(function(m){return m.feeTypeId;}));
								var invalid = originalIds.filter(function(id){return !masterSet.has(id);});
								var summary = [];
								summary.push('Original IDs sent: '+originalIds.length);
								summary.push('Active groups now: '+groups.length);
								summary.push('IDs appearing as available (not grouped): '+inAvailable.length + (inAvailable.length? ' -> '+inAvailable.join(','):'') );
								if (invalid.length) summary.push('IDs invalid/inactive (not in master list): '+invalid.join(','));
								var msg = 'Synchronization reported success but zero groups returned. Deep diagnosis:\n'+summary.join('\n');
								Helper.showMessage('Synchronization Diagnosis', msg, null, Ext.MessageBox.WARNING);
							},
							failure: function(){ Helper.showMessage('Synchronization Diagnosis', 'Failed master list fetch during diagnosis.', null, Ext.MessageBox.WARNING); }
						});
					},
					failure: function(){ Helper.showMessage('Synchronization Diagnosis', 'Failed available list fetch during diagnosis.', null, Ext.MessageBox.WARNING); }
				});
			},
			failure: function(){ Helper.showMessage('Synchronization Diagnosis', 'Failed active group fetch during diagnosis.', null, Ext.MessageBox.WARNING); }
		});
	}
});
