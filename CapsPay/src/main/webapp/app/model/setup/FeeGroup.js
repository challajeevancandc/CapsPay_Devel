Ext.define('CapsPay.model.setup.FeeGroup', {
	extend: 'Ext.data.Model',
	fields: [
		{ name: 'feeGroupId', type: 'int', mapping: 'feePeriodId' },
		{ name: 'feePeriodId', type: 'int' }, // Backend field name
		{ name: 'startDate', type: 'date', dateFormat: 'Y-m-d',
			convert: function(v) {
				if (!v) return null;
				if (Ext.isDate(v)) return v;
				// Parse Y-m-d format without timezone conversion
				if (typeof v === 'string' && /^\d{4}-\d{2}-\d{2}$/.test(v)) {
					var parts = v.split('-');
					return new Date(parseInt(parts[0], 10), parseInt(parts[1], 10) - 1, parseInt(parts[2], 10));
				}
				return Ext.Date.parse(v, 'Y-m-d') || Ext.Date.parse(v, 'c') || new Date(v);
			}
		},
		{ name: 'endDate', type: 'date', dateFormat: 'Y-m-d',
			convert: function(v) {
				if (!v) return null;
				if (Ext.isDate(v)) return v;
				// Parse Y-m-d format without timezone conversion
				if (typeof v === 'string' && /^\d{4}-\d{2}-\d{2}$/.test(v)) {
					var parts = v.split('-');
					return new Date(parseInt(parts[0], 10), parseInt(parts[1], 10) - 1, parseInt(parts[2], 10));
				}
				return Ext.Date.parse(v, 'Y-m-d') || Ext.Date.parse(v, 'c') || new Date(v);
			}
		},
		// Frontend convenience fields (mapped from startDate/endDate)
		{ name: 'arrivalStartDate', type: 'date', dateFormat: 'Y-m-d', mapping: 'startDate',
			convert: function(v) {
				console.log('MODEL CONVERT arrivalStartDate -> Input:', v, 'Type:', typeof v);
				if (!v) return null;
				if (Ext.isDate(v)) {
					console.log('MODEL CONVERT arrivalStartDate -> Already a Date:', v);
					return v;
				}
				// Parse Y-m-d format without timezone conversion
				if (typeof v === 'string' && /^\d{4}-\d{2}-\d{2}$/.test(v)) {
					var parts = v.split('-');
					var result = new Date(parseInt(parts[0], 10), parseInt(parts[1], 10) - 1, parseInt(parts[2], 10));
					console.log('MODEL CONVERT arrivalStartDate -> Parsed Y-m-d:', v, '-> Result:', result);
					return result;
				}
				var fallback = Ext.Date.parse(v, 'Y-m-d') || Ext.Date.parse(v, 'c') || new Date(v);
				console.log('MODEL CONVERT arrivalStartDate -> Fallback parse:', fallback);
				return fallback;
			}
		},
		{ name: 'arrivalEndDate', type: 'date', dateFormat: 'Y-m-d', mapping: 'endDate',
			convert: function(v) {
				console.log('MODEL CONVERT arrivalEndDate -> Input:', v, 'Type:', typeof v);
				if (!v) return null;
				if (Ext.isDate(v)) {
					console.log('MODEL CONVERT arrivalEndDate -> Already a Date:', v);
					return v;
				}
				// Parse Y-m-d format without timezone conversion
				if (typeof v === 'string' && /^\d{4}-\d{2}-\d{2}$/.test(v)) {
					var parts = v.split('-');
					var result = new Date(parseInt(parts[0], 10), parseInt(parts[1], 10) - 1, parseInt(parts[2], 10));
					console.log('MODEL CONVERT arrivalEndDate -> Parsed Y-m-d:', v, '-> Result:', result);
					return result;
				}
				var fallback = Ext.Date.parse(v, 'Y-m-d') || Ext.Date.parse(v, 'c') || new Date(v);
				console.log('MODEL CONVERT arrivalEndDate -> Fallback parse:', fallback);
				return fallback;
			}
		},
		{ name: 'capAmount', type: 'number' },
		{ name: 'deleted', type: 'int', defaultValue: 0, mapping: 'isDeleted' },
		{ name: 'isDeleted', type: 'int', defaultValue: 0 }, // Backend field name
		{ name: 'updateCount', type: 'int', defaultValue: 0 },
		{ name: 'createDatetime', type: 'date', dateFormat: 'c',
			convert: function(v) {
				if (!v) return null;
				if (Ext.isDate(v)) return v;
				return Ext.Date.parse(v, 'c') || Ext.Date.parse(v, 'Y-m-d H:i:s') || new Date(v);
			}
		},
		{ name: 'createUser', type: 'int' },
		{ name: 'updateDatetime', type: 'date', dateFormat: 'c',
			convert: function(v) {
				if (!v) return null;
				if (Ext.isDate(v)) return v;
				return Ext.Date.parse(v, 'c') || Ext.Date.parse(v, 'Y-m-d H:i:s') || new Date(v);
			}
		},
		{ name: 'updateUser', type: 'int' }
	],
	idProperty: 'feeGroupId',
	proxy: {
		type: 'ajax',
		api: {
			read: 'feePeriodController/getFeePeriodList',
			create: 'feePeriodController/createFeePeriod',
			update: 'feePeriodController/updateFeePeriod',
			destroy: 'feePeriodController/deleteFeePeriod'
		},
		reader: {
			type: 'json',
			rootProperty: 'data',
			totalProperty: 'totalRecords',
			successProperty: 'success'
		},
		writer: {
			type: 'json',
			writeAllFields: false,
			rootProperty: 'data',
			// Transform frontend fields to backend fields
			transform: {
				fn: function(data, request) {
					var transformed = {
						feePeriodId: data.feeGroupId || data.feePeriodId,
						startDate: data.startDate || data.arrivalStartDate,
						endDate: data.endDate || data.arrivalEndDate,
						capAmount: data.capAmount,
						updateCount: data.updateCount
					};
					// Only include ID for update operations
					if (request.getAction() === 'update') {
						transformed.feePeriodId = data.feeGroupId || data.feePeriodId;
					}
					return transformed;
				},
				scope: this
			}
		},
		extraParams: {
			year: null
		}
	}
});
