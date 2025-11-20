Ext.define('CapsPay.view.adminview.setup.feegroup.FeeGroup', {
	extend: 'Ext.form.Panel',
	xtype: 'setup-feegroup',
	title: 'Fee Groups',
	requires: [
		'Ext.container.Container',
		'Ext.grid.filters.Filters',
		'CapsPay.view.adminview.setup.feegroup.FeeGroupController',
		'CapsPay.view.adminview.setup.feegroup.FeeGroupModel',
		'CapsPay.view.adminview.setup.feegroup.FeeGroupForm',
		'CapsPay.model.setup.FeeGroup',
		'CapsPay.model.setup.FeeTypeGroup',
		'CapsPay.model.setup.FeeType'
	],
	controller: 'setup-feegroup-viewctrl',
	viewModel: {
		type: 'setup-feegroup-viewmodel'
	},

	listeners: {
		afterrender: 'afterViewRender',
		activate: 'onViewActivate'
	},

	gridReference: 'feeGroupGrid',
	formReference: 'feeGroupForm',

	layout: {
		type: 'border',
		align: 'stretch',
		pack: 'start'
	},

	items: [{
		region: 'north',
		xtype: 'toolbar',
		height: 50,
		items: [{
			xtype: 'label',
			text: 'Filter by Year:',
			margin: '0 10 0 10'
		}, {
			xtype: 'combo',
			reference: 'yearFilterCombo',
			width: 150,
			valueField: 'year',
			displayField: 'displayYear',
			queryMode: 'local',
			editable: false,
			emptyText: 'Select Year...',
			bind: {
				store: '{yearComboList}'
			},
			listeners: {
				change: 'onYearChange'
			}
		}, {
			xtype: 'button',
			text: 'Clear',
			handler: function(btn) {
				var grid = btn.up('setup-feegroup').down('customgrid');
				if (grid && grid.getSelectionModel) {
					grid.getSelectionModel().deselectAll();
				}
			}
		}]
	}, {
		region: 'center',
		xtype: 'customgrid',
		enableGridFilter: true,
		enableGridRefreshBtn: false,
		modelName: 'CapsPay.model.setup.FeeGroup',
		reference: 'feeGroupGrid',
		bind: {
			store: '{setupFeeGroupList}'
		},
		viewConfig: {
			enableTextSelection: true,
			stripeRows: true
		},
		columns: [{
			xtype: 'rownumberer',
			width: 50,
			resizable: false
		}, {
			text: 'Fee Group Id',
			hidden: true,
			dataIndex: 'feeGroupId',
			flex: 1
		}, {
			text: 'Arrival Start Date',
			dataIndex: 'arrivalStartDate',
			flex: 1,
			minWidth: 150,
			filterField: true,
			renderer: function(value) {
				if (!value) return '';
				if (Ext.isDate(value)) {
					// Use Ext.Date.format for native Date objects
					return Ext.Date.format(value, 'Y-m-d');
				}
				return value;
			}
		}, {
			text: 'Arrival End Date',
			dataIndex: 'arrivalEndDate',
			flex: 1,
			minWidth: 150,
			filterField: true,
			renderer: function(value) {
				if (!value) return '';
				if (Ext.isDate(value)) {
					// Use Ext.Date.format for native Date objects
					return Ext.Date.format(value, 'Y-m-d');
				}
				return value;
			}
		}, {
			text: 'Per Person Cap Amount',
			dataIndex: 'capAmount',
			flex: 1,
			minWidth: 180,
			align: 'right',
			renderer: function(value) {
				if (value === null || value === undefined || value === '') return '';
				var numValue = parseFloat(value);
				if (isNaN(numValue)) return value;
				return Ext.util.Format.currency(numValue, '$', 2);
			},
			filterField: true
		}, {
			text: 'Created Date',
			dataIndex: 'createDatetime',
			flex: 1,
			minWidth: 150,
			xtype: 'datecolumn',
			format: 'm/d/Y H:i',
			hidden: true
		}, {
			text: 'Updated Date',
			dataIndex: 'updateDatetime',
			flex: 1,
			minWidth: 150,
			xtype: 'datecolumn',
			format: 'm/d/Y H:i',
			hidden: true
		}],

		selModel: {
			type: 'rowmodel',
			allowDeselect: true // Allow deselection of rows
		},
		listeners: {
			itemmousedown: function(view, record, item, index, e) {
				var selModel = view.getSelectionModel();
				if (selModel.isSelected(record)) {
					selModel.deselect(record);
					// Prevent default selection behavior
					e.preventDefault();
					return false;
				}
			}
		}
	}, {
		region: 'south',
		xtype: 'setup-feegroupform',
		reference: 'feeGroupForm',
		split: true,
		collapsible: true,
		collapsed: false,
		height: 600,
		title: 'Fee Group Details'
	}]
});
