/**
 * Client - Client Truck Loading Date detail view .
 * 
 * @author kshahu
 */ 

Ext.define('CapsPay.view.adminview.client.clienttruckloadingdates.ClientTruckLoadingDate', {
	extend : 'Ext.container.Container',
	xtype : 'client-clienttruckloadingdate',
	title : 'Client Truck-loading Dates',
	requires : [ 'Ext.container.Container',
			'CapsPay.view.adminview.client.clienttruckloadingdates.ClientTruckLoadingDateModel',
			'CapsPay.view.adminview.client.clienttruckloadingdates.ClientTruckLoadingDateController',
			'CapsPay.view.adminview.client.clienttruckloadingdates.ClientTruckLoadingDateForm' ],
	controller : 'client-clienttruckloadingdate-viewctrl',
	viewModel : {
		type : 'client-clienttruckloadingdate-viewmodel'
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
			name : 'yearKey',
			emptyText : 'Select year...',
			reference : 'yearCmbForClientTruckLoadingDate',
			queryMode : 'local',
			width : '60%',
			labelWidth : 50,
			maxWidth : 200,
			editable : true,
			maxLength : 4,
			bind : {
				store : '{truckLoadingYearComboList}'
			},
			listeners : {
				select : 'populateClientTruckLoadingDateBasedUponYear'
			}

		}],
		columns : [ {
			xtype : 'rownumberer'
		}, {
			text : 'ClientVenueLoadDate Id',
			minWidth : 130,
			hidden : true,
			dataIndex : 'clientTruckLoadingDateId'
		}, {
			xtype : 'datecolumn',
			text : 'Load Date',
			minWidth : 100,
			flex:1,
			renderer: Ext.util.Format.dateRenderer('Y-m-d'),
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
			xtype : 'datecolumn',
			text : 'Update DateTime',
			format:'Y-m-d h:i:s',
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
		url : 'clientTruckLoadingDateController/saveOrUpdateClientTruckLoadingDate',
		region : 'south',
		flex : 1,
		maxHeight : 120,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		permissionType : 'VenueLoadDate',
		reference : 'clientTruckLoadingDateForm'
	}

	]
});