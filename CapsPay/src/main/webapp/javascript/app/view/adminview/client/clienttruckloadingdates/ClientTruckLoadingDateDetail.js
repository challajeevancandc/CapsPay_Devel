/**
 * Client - Client Truck Loading Date detail view .
 * 
 * @author kshahu
 */ 

Ext.define('CapsPay.view.adminview.client.clienttruckloadingdates.ClientTruckLoadingDateDetail', {
	extend : 'Ext.container.Container',
	xtype : 'client-clienttruckloadingdatedetail',
	title : 'Client Truck-loading Dates',
	requires : [ 'Ext.container.Container',
			'CapsPay.view.adminview.client.clienttruckloadingdates.ClientTruckLoadingDateDetailModel',
			'CapsPay.view.adminview.client.clienttruckloadingdates.ClientTruckLoadingDateDetailController',
			'CapsPay.view.adminview.client.clienttruckloadingdates.ClientTruckLoadingDateForm' ],
	controller : 'client-clienttruckloadingdatedetail-viewctrl',
	viewModel : {
		type : 'client-clienttruckloadingdatedetail-viewmodel'
	},
	// added property to get the grid object and form xtype dynamically
	gridReference : 'clientTruckLoadingDateGrid',
	formReference : 'clientTruckLoadingDateForm',
	// End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},

	items : [ {
		xtype : 'customgrid',
		// this model name property is used to add column level filter based
		// upon model data type
		modelName : 'CapsPay.model.client.ClientTruckLoadingDate',
		reference : 'clientTruckLoadingDateGrid',
		tbar : [ {
			xtype : 'combo',
			selectOnFocus : true,
			fieldLabel : 'Year',
			cls : 'tbLblCls',
			labelSeparator : '',
			valueField : 'year',
			displayField : 'year',
			emptyText : 'Select year...',
			reference : 'yearCmbForClientTruckLoadingDate',
			queryMode : 'local',
			width : '60%',
			labelWidth : 50,
			maxWidth : 200,
			editable : true,
			maxLength : 4,
			/*bind : {
				store : '{yearList}'
			},*/
			listeners : {
				select : 'onYearSelect'
			}

		}],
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
			store : '{clientTruckLoadingDateList}'
		},
		flex : 2,
		split : true
	}, {
		xtype : 'client-clienttruckloadingdateForm',
		url : '',
		region : 'south',
		flex : 1,
		maxHeight : 120,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		reference : 'clientTruckLoadingDateForm'
	}

	],
	listeners:{
		afterrender : 'populateYearCombo'
	}
});