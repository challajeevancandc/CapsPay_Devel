/**
 * Setup- holiday date detail view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.holidaydates.HolidayDateDetail', {
	extend : 'Ext.container.Container',
	xtype : 'setup-holidaydatesdetail',
	title : 'Holiday Dates',
	requires : [ 'Ext.container.Container', 'Ext.grid.filters.Filters',
			'CapsPay.view.adminview.setup.holidaydates.HolidayDateDetailController',
			'CapsPay.view.adminview.setup.holidaydates.HolidayDateDetailModel',
			'CapsPay.view.adminview.setup.holidaydates.HolidayDateForm' ],
	controller : 'setup-holidaydatedetail-viewctrl',
	viewModel : {
		type : 'setup-holidaydatedetail-viewmodel'
	},
	// added property to get the grid object and form xtype dynamically
	gridReference : 'holidayDateGrid',
	formReference : 'holidayDateForm',
	// End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [ {
		region : 'center',
		xtype : 'customgrid',
		// this model name property is used to add column level filter based
		// upon model data type
		modelName : 'CapsPay.model.setup.HolidayDate',
		reference : 'holidayDateGrid',
		// titleText : 'Holiday Dates',
		tbar : [ {
			xtype : 'combo',
			selectOnFocus : true,
			fieldLabel : 'Year',
			cls : 'tbLblCls',
			labelSeparator : '',
			valueField : 'year',
			displayField : 'year',
			name : 'year',
			emptyText : 'Select Year...',
			reference : 'gridHolidayYearCmb',
			queryMode : 'local',
			width : '50%',
			maxWidth : 200,
			labelWidth : 50,
			listConfig : {
				minWidth : 150
			},
			bind : {
				store : '{holidayYearsList}'
			},
			listeners : {
				select : 'onHolidayYearSelect'
			}

		}],
		columns : [ {
			xtype : 'rownumberer',
			width : 40
		}, {
			text : 'IdHoliday Date',
			flex : 1,
			hidden : true,
			minWidth : 100,
			flex : 1,
			dataIndex : 'idHolidayDate'
		}, {
			text : 'Holiday Code',
			minWidth : 200,
			hidden : true,
			flex : 1,
			dataIndex : 'holidayCode'
		}, {
			text : 'Holiday Date',
			minWidth : 150,
			flex : 1,
			renderer : Ext.util.Format.dateRenderer('Y-m-d'),
			dataIndex : 'holidayDate'
		}, {
			text : 'Holiday Name',
			minWidth : 300,
			flex : 1,
			dataIndex : 'holidayName'
		}, {
			text : 'IdHoliday Def',
			minWidth : 100,
			hidden : true,
			flex : 1,
			dataIndex : 'idHolidayDef'
		}, {
			text : 'updateDateTime',
			minWidth : 130,
			hidden : true,
			flex : 1,
			dataIndex : 'updateDatetime'
		}, {
			text : 'Update User',
			minWidth : 130,
			hidden : true,
			flex : 1,
			dataIndex : 'updateUser'
		}, {
			text : 'Update Count',
			minWidth : 130,
			hidden : true,
			flex : 1,
			dataIndex : 'updateCount'
		} ],
		bind : {
			store : '{setupHolidayDatesList}'
		},
		flex : 1,
		listeners : {
			itemclick : 'onHolidayDateSelect'
		}
	}, {
		xtype : 'setup-holidaydateform',
		region : 'south',
		url : '',
		flex : 2,
		maxHeight : 220,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		isCopyBtn : false,
		isCopyPrevYear : true,
		reference : 'holidayDateForm'
	}

	]
});