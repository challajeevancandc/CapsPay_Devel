Ext.define('CapsPay.model.setup.FeeGroup', {
	extend: 'Ext.data.Model',
	fields: [
		{ name: 'feeGroupId', type: 'int', mapping: 'feePeriodId' },
		{ name: 'feePeriodId', type: 'int' }, // Backend field name
		{ name: 'startDate', type: 'date', dateFormat: 'Y-m-d' },
		{ name: 'endDate', type: 'date', dateFormat: 'Y-m-d' },
		// Frontend convenience fields (mapped from startDate/endDate)
		{ name: 'arrivalStartDate', type: 'date', dateFormat: 'Y-m-d', convert: function(v, record) {
			return record.get('startDate') || v;
		}},
		{ name: 'arrivalEndDate', type: 'date', dateFormat: 'Y-m-d', convert: function(v, record) {
			return record.get('endDate') || v;
		}},
		{ name: 'capAmount', type: 'number' },
		{ name: 'deleted', type: 'int', defaultValue: 0, mapping: 'isDeleted' },
		{ name: 'isDeleted', type: 'int', defaultValue: 0 }, // Backend field name
		{ name: 'updateCount', type: 'int', defaultValue: 0 },
		{ name: 'createDatetime', type: 'date', dateFormat: 'Y-m-d H:i:s', mapping: 'createdOn' },
		{ name: 'createdOn', type: 'date', dateFormat: 'Y-m-d H:i:s' }, // Backend field name
		{ name: 'createUser', type: 'int', mapping: 'createdBy' },
		{ name: 'createdBy', type: 'int' }, // Backend field name
		{ name: 'updateDatetime', type: 'date', dateFormat: 'Y-m-d H:i:s', mapping: 'updatedOn' },
		{ name: 'updatedOn', type: 'date', dateFormat: 'Y-m-d H:i:s' }, // Backend field name
		{ name: 'updateUser', type: 'int', mapping: 'updatedBy' },
		{ name: 'updatedBy', type: 'int' } // Backend field name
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

