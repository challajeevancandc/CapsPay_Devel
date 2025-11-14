Ext.define('CapsPay.model.setup.FeeGroup', {
	extend: 'Ext.data.Model',
	fields: [
		{ name: 'feeGroupId', type: 'int', mapping: 'feePeriodId' },
		{ name: 'feePeriodId', type: 'int' }, // Backend field name
		{ name: 'startDate', type: 'date', dateFormat: 'c' },
		{ name: 'endDate', type: 'date', dateFormat: 'c' },
		// Frontend convenience fields (mapped from startDate/endDate)
		{ name: 'arrivalStartDate', type: 'date', dateFormat: 'c' },
		{ name: 'arrivalEndDate', type: 'date', dateFormat: 'c' },
		{ name: 'capAmount', type: 'number' },
		{ name: 'deleted', type: 'int', defaultValue: 0, mapping: 'isDeleted' },
		{ name: 'isDeleted', type: 'int', defaultValue: 0 }, // Backend field name
		{ name: 'updateCount', type: 'int', defaultValue: 0 },
		{ name: 'createDatetime', type: 'date', dateFormat: 'c', mapping: 'createdOn', /** Primary audit created timestamp (maps backend createdOn). */
			convert: function(v) {
				if (!v) return null;
				if (Ext.isDate(v)) return v;
				// Try ISO first then fallback parse
				return Ext.Date.parse(v, 'c') || Ext.Date.parse(v, 'Y-m-d H:i:s') || new Date(v);
			}
		},
		/**
		 * @deprecated Use createDatetime. Retained for backward compatibility with any legacy code paths.
		 */
		{ name: 'createdOn', type: 'date', dateFormat: 'c' }, // Backend field name
		{ name: 'updateDatetime', type: 'date', dateFormat: 'c', mapping: 'updatedOn', /** Primary audit updated timestamp (maps backend updatedOn). */
			convert: function(v) {
				if (!v) return null;
				if (Ext.isDate(v)) return v;
				return Ext.Date.parse(v, 'c') || Ext.Date.parse(v, 'Y-m-d H:i:s') || new Date(v);
			}
		},
		/**
		 * @deprecated Use updateDatetime. Retained for backward compatibility with any legacy code paths.
		 */
		{ name: 'updatedOn', type: 'date', dateFormat: 'c' }, // Backend field name
		{ name: 'createUser', type: 'int', mapping: 'createdBy' },
		{ name: 'createdBy', type: 'int' }, // Backend field name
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
					// Include legacy audit fields only for update (backend sets them on create)
					if (request.getAction() === 'update') {
						if (data.createDatetime) {
							transformed.createdOn = Ext.Date.format(data.createDatetime, 'c');
						}
						if (data.updateDatetime) {
							transformed.updatedOn = Ext.Date.format(data.updateDatetime, 'c');
						}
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
