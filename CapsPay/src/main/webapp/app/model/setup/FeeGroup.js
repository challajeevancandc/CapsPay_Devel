Ext.define('CapsPay.model.setup.FeeGroup', {
	extend: 'Ext.data.Model',
	fields: [
		{ name: 'feeGroupId', type: 'int', mapping: 'feePeriodId' },
		{ name: 'feePeriodId', type: 'int' },
		{ name: 'startDate', type: 'date', dateFormat: 'Y-m-d',
			convert: function(v) {
				if (!v) return null;
				if (Ext.isDate(v)) return v;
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
				if (typeof v === 'string' && /^\d{4}-\d{2}-\d{2}$/.test(v)) {
					var parts = v.split('-');
					return new Date(parseInt(parts[0], 10), parseInt(parts[1], 10) - 1, parseInt(parts[2], 10));
				}
				return Ext.Date.parse(v, 'Y-m-d') || Ext.Date.parse(v, 'c') || new Date(v);
			}
		},
		{ name: 'arrivalStartDate', type: 'date', dateFormat: 'Y-m-d', mapping: 'startDate',
			convert: function(v) {
				if (!v) return null;
				if (Ext.isDate(v)) {
					return v;
				}
				if (typeof v === 'string' && /^\d{4}-\d{2}-\d{2}$/.test(v)) {
					var parts = v.split('-');
					return new Date(parseInt(parts[0], 10), parseInt(parts[1], 10) - 1, parseInt(parts[2], 10));
				}
				return Ext.Date.parse(v, 'Y-m-d') || Ext.Date.parse(v, 'c') || new Date(v);
			}
		},
		{ name: 'arrivalEndDate', type: 'date', dateFormat: 'Y-m-d', mapping: 'endDate',
			convert: function(v) {
				if (!v) return null;
				if (Ext.isDate(v)) {
					return v;
				}
				if (typeof v === 'string' && /^\d{4}-\d{2}-\d{2}$/.test(v)) {
					var parts = v.split('-');
					return new Date(parseInt(parts[0], 10), parseInt(parts[1], 10) - 1, parseInt(parts[2], 10));
				}
				return Ext.Date.parse(v, 'Y-m-d') || Ext.Date.parse(v, 'c') || new Date(v);
			}
		},
		{ name: 'capAmount', type: 'number' },
		{ name: 'deleted', type: 'int', defaultValue: 0, mapping: 'isDeleted' },
		{ name: 'isDeleted', type: 'int', defaultValue: 0 },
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
			transform: {
				fn: function(data, request) {
					var transformed = {
						feePeriodId: data.feeGroupId || data.feePeriodId,
						startDate: data.startDate || data.arrivalStartDate,
						endDate: data.endDate || data.arrivalEndDate,
						capAmount: data.capAmount,
						updateCount: data.updateCount
					};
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
