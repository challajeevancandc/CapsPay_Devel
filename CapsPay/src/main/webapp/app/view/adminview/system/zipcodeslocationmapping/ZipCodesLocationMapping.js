/**
 * Admin's system - Zip Codes Location Mapping detail view
 * @author Sh@un
 */

Ext.define('CapsPay.view.adminview.system.zipcodeslocationmapping.ZipCodesLocationMapping', {
	extend : 'Ext.form.Panel',
	xtype : 'system-zipcodeslocationmapping',
	title : 'Zip Codes Location Mapping',
	requires : ['Ext.container.Container', 'Ext.form.Panel',
				'CapsPay.view.adminview.system.zipcodeslocationmapping.ZipCodesLocationMappingModel',
				'CapsPay.view.adminview.system.zipcodeslocationmapping.ZipCodesLocationMappingController',
				'CapsPay.view.adminview.system.zipcodeslocationmapping.ZipCodesLocationMappingForm'],
	controller : 'system-zipcodeslocationmapping-viewctrl',
	viewModel : {
		type : 'system-zipcodeslocationmapping-viewmodel'
	},
	// added property to get the grid object and form dynamically
	gridReference : 'zipCodesLocationMappingGrid',
	formReference : 'zipCodesLocationMappingForm',
	// End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [{
		region : 'center',
		xtype : 'customgrid',
		enableGridFilter : true,
		// this model name property is used to add column level filter based upon model data type
		modelName : 'CapsPay.model.system.ZipCodesLocationMapping',
		reference : 'zipCodesLocationMappingGrid',
		tbar : [{
			xtype : 'combo',
			selectOnFocus : true,
			fieldLabel : 'State',
			emptyText : 'Select State Code...',
			bind : {
				store : '{stateComboList}'
			},
			valueField : 'state',
			displayField : 'state',
			queryMode : 'local',
			labelWidth: 50,
			labelSeparator: '',
			maxWidth : 250,
			width : '35%',
			tpl : Ext.create('Ext.XTemplate', '<tpl for=".">', '<div class="x-boundlist-item">', '{state} - {name}', '</div>', '</tpl>'),
			// name : 'locationState',
			reference : 'stateCombo',
			listeners : {
				select : 'onStateComboSelect'
			}
		},{
			xtype : 'combo',
			selectOnFocus : true,
			fieldLabel : 'Location Name',
			emptyText : 'Select Location Code...',
			bind : {
				store : '{locationCodeList}'
			},
			valueField : 'locationId',
			displayField : 'locationName',
			queryMode : 'local',
			labelWidth: 100,
			// bodyPadding: '5 0 5 0',
			labelSeparator: '',
			width: '30%',
			maxWidth: 450,
			listConfig: {
				minWidth: 150
			},
			//tpl : Ext.create('Ext.XTemplate', '<tpl for=".">', '<div class="x-boundlist-item">', '{state} - {locationName}', '</div>', '</tpl>'),
			name : 'locationState',
			reference : 'locationStateCodeCombo',
			listeners : {
				select : 'onLocationCodeSelect'
			}
		}],
		selModel : {
			mode : 'MULTI'
		},
		columns : [{
			xtype : 'rownumberer',
			width : 40
		}, {
			text : 'Zip Code',
			minWidth : 70,
			flex : 1,
			filterField : true,
			dataIndex : 'zipCode'
		}, {
			text : 'Loc Code',
			minWidth : 200,
			flex : 1,
			filterField : true,
			dataIndex : 'locationCode'
		}, {
			text : 'Loc Name',
			minWidth : 200,
			flex : 1,
			dataIndex : 'locationName'
		}, {
			text : 'Loc State',
			minWidth : 100,
			flex : 1,
			dataIndex : 'locationState'
		}, {
			text : 'LocationId',
			minWidth: 80,
			hidden: true,
			flex: 1,
			dataIndex: 'locationId'
		}, {
			text : 'Update Count',
			minWidth : 130,
			hidden : true,
			flex : 1,
			dataIndex : 'updateCount'
		}, {
			text : 'Update User',
			minWidth : 130,
			hidden : true,
			flex : 1,
			dataIndex : 'updateUser'
		}, {
			text : 'UpdateDateTime',
			minWidth : 130,
			hidden : true,
			flex : 1,
			dataIndex : 'updateDatetime'
		}],
		bind : {
			store : '{zipCodesGridLocationMappingList}'
		},
		flex : 1
	}, {
		xtype : 'system-zipcodeslocationmappingform',
		url : 'zipCodesLocationMappingController/saveOrUpdateZipCodesLocation',
		region : 'south',
		flex : 1.7,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		permissionType : 'ZipCodes',
		reference : 'zipCodesLocationMappingForm'
	}]
	// listeners : {
	// 	afterrender : 'afterViewRender'
	// }
});