/**
 * Client - Truck Loading Date detail view .
 * 
 * @author svangara
 */ 

Ext.define('CapsPay.view.mainview.client.truckloadingdates.TruckLoadingDate', {
	extend : 'Ext.container.Container',
	xtype : 'client-truckloadingdate',
	title : 'Truck-loading Dates',
	requires : [ 'Ext.container.Container',
			'CapsPay.view.mainview.client.truckloadingdates.TruckLoadingDateModel',
			'CapsPay.view.mainview.client.truckloadingdates.TruckLoadingDateController',
			'CapsPay.view.mainview.client.truckloadingdates.TruckLoadingDateForm' ],
	controller : 'client-truckloadingdate-viewctrl',
	viewModel : {
		type : 'client-truckloadingdate-viewmodel'
	},
	// added property to get the grid object and form xtype dynamically
	gridReference : 'truckLoadingDateGrid',
	formReference : 'truckLoadingDateForm',
	// End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},

	items : [ {
		xtype : 'customgrid',
		reference : 'truckLoadingDateGrid',
		tbar : [ {
			xtype : 'combo',
			selectOnFocus : true,
			labelSeparator : '',
			cls : 'tbLblCls',
			fieldLabel : 'Year',
			valueField : 'year',
			displayField : 'year',
			emptyText : 'Select year...',
			reference : 'yearCmbForTruckLoadingDate',
			queryMode : 'local',
			width : '60%',
			labelWidth : 40,
			maxWidth : 150,
			editable : true,
			maxLength : 4,
			/*bind : {
				store : '{yearList}'
			},*/
			listeners : {
				select : 'onYearSelect'
			}

		} ],
		columns : [ {
			xtype : 'rownumberer'
		}, {
			text : 'IdclientVenueLoadDate',
			minWidth : 130,
			hidden : true,
			dataIndex : 'id'
		}, {
			text : 'Load Date',
			minWidth : 100,
			flex:1,
			dataIndex : 'loadDate'
		},{
			text : 'Update Count',
			minWidth : 100,
			hidden : true,
			dataIndex : 'updateCount'
		}, {
			text : 'Update User',
			minWidth : 100,
			hidden : true,
			dataIndex : 'updateUser'
		}, {
			text : 'Update DateTime',
			minWidth : 150,
			hidden : true,
			dataIndex : 'updateDatetime',
			flex : 1
		}
		],
		region : 'center',
		bind : {
			store : '{truckLoadingDateList}'
		},
		flex : 2,
		split : true
	}, {
		xtype : 'client-truckloadingdateForm',
		url : '',
		region : 'south',
		flex : 1,
		maxHeight : 100,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		reference : 'truckLoadingDateForm'
	}

	],
	listeners:{
		afterrender : 'populateYearCombo'
	}
});