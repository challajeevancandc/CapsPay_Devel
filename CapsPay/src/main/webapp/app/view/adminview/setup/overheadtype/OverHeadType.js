/**
 * Admin's setup - Over Head Type detail view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.overheadtype.OverHeadType',
{
	extend : 'Ext.container.Container',
	xtype : 'setup-overheadtype',
	title : 'Overhead Type',
	requires : [
			'Ext.container.Container',
			'Ext.grid.filters.Filters',
			'CapsPay.view.adminview.setup.overheadtype.OverHeadTypeController',
			'CapsPay.view.adminview.setup.overheadtype.OverHeadTypeModel',
			'CapsPay.view.adminview.setup.overheadtype.OverHeadTypeForm' ],
	controller : 'setup-overheadtype-viewctrl',
	viewModel : {
		type : 'setup-overheadtype-viewmodel'
	},
	// added property to get the grid object and form xtype
	// dynamically
	gridReference : 'overheadTypeGrid',
	formReference : 'overheadTypeForm',
	// End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [
			{
				region : 'center',
				xtype : 'customgrid',
				enableGridFilter : true,
				// this model name property is used to add column level filter based
				// upon model data type
				modelName : 'CapsPay.model.setup.OverHeadType',
//				titleText : 'Overhead Type',
				reference : 'overheadTypeGrid',
				columns : [
						{
							xtype : 'rownumberer',
							width : 40
						},
						{
							text : 'OverheadTypeId',
							hidden : true,
							minWidth : 200,
							//flex : 1,
							dataIndex : 'overheadTypeId'
						},
						{
							text : 'Overhead Type',
							minWidth : 200,
							// flex : 1,
							dataIndex : 'overheadType',
							filterField:true 
						},
						{
							text : 'Description',
							minWidth : 350,
						    flex : 1,
							dataIndex : 'description',
							filterField:true 
						},
						 {
							text : 'Update User',
							minWidth : 130,
							hidden : true,
							// flex : 1,
							dataIndex : 'updateUser'
						}, {
							text : 'updateDateTime',
							minWidth : 130,
							hidden : true,
							// flex : 1,
							dataIndex : 'updateDatetime'
						}, {
							text : 'Update Count',
							minWidth : 130,
							hidden : true,
							// flex : 1,
							dataIndex : 'updateCount'
						} ],
				bind : {
					store : '{setupOverheadTypeList}'
				},
				flex : 1
			}, {
				xtype : 'setup-overheadtypeform',
				region : 'south',
				url : 'overheadTypeController/saveOrUpdateOverheadType',
				flex : 1,
				maxHeight : 170,
				split : true,
				collapsible : true,
				hideCollapseTool : true,
				header : false,
				isCopyBtn : false,
				permissionType : 'CcOverheadType',
				reference : 'overheadTypeForm'
			} ]
});