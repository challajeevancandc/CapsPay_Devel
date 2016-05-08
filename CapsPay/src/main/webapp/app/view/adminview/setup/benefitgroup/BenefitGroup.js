/**
 * Admin's setup - Benefit Group detail view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.benefitgroup.BenefitGroup',
{
	extend : 'Ext.container.Container',
	xtype : 'setup-benefitgroup',
	title : 'Benefit Group',
	requires : [
			'Ext.container.Container',
			'Ext.grid.filters.Filters',
			'CapsPay.view.adminview.setup.benefitgroup.BenefitGroupController',
			'CapsPay.view.adminview.setup.benefitgroup.BenefitGroupModel',
			'CapsPay.view.adminview.setup.benefitgroup.BenefitGroupForm' ],
	controller : 'setup-benefitgroup-viewctrl',
	viewModel : {
		type : 'setup-benefitgroup-viewmodel'
	},
	// added property to get the grid object and form xtype
	// dynamically
	gridReference : 'benefitGroupGrid',
	formReference : 'benefitGroupform',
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
				modelName : 'CapsPay.model.setup.BenefitGroup',
//				titleText : 'Benefit Group',
				reference : 'benefitGroupGrid',
				columns : [
						{
							xtype : 'rownumberer',
							resizable : true,
							minWidth : 45
						},
						{
							text : 'BenefitGroupId',
							hidden : true,
							minWidth : 200,
							dataIndex : 'benefitGroupId'
						},
						{
							text : 'Benefit Group',
							minWidth : 200,
							dataIndex : 'benefitGroup',
							filterField:true 
						},
						{
							text : 'Description',
							minWidth : 400,
						    flex : 1,
							dataIndex : 'description',
							filterField:true 
						},
						{
							text : 'Address 1',
							minWidth : 100,
							hidden:true,
							dataIndex : 'address1',
							filterField:true 
						},
						{
							text : 'Address 2',
							minWidth : 100,
							hidden:true,
							dataIndex : 'address2',
							filterField:true 
						},
						{
							text : 'City',
							minWidth : 100,
							hidden:true,
							dataIndex : 'city',
							filterField:true 
						},
						{
							text : 'State',
							minWidth : 100,
							hidden:true,
							dataIndex : 'state',
							filterField:true 
						},
						{
							text : 'Zip',
							minWidth : 100,
							hidden:true,
							dataIndex : 'zip',
							filterField:true 
						},
						{
							text : 'Country',
							minWidth : 100,
							hidden:true,
							dataIndex : 'country',
							filterField:true 
						},
						{
							text : 'Phone 1',
							minWidth : 100,
							hidden:true,
							dataIndex : 'phone1',
							filterField:true 
						},
						/*{
							text : 'Phone 2',
							minWidth : 100,
							hidden:true,
						    //flex : 1,
							dataIndex : 'phone2'
						},
						{
							text : 'Fax',
							minWidth : 100,
							hidden:true,
						    //flex : 1,
							dataIndex : 'fax'
						},*/
						{
							text : 'Email',
							minWidth : 100,
							hidden:true,
						    //flex : 1,
							dataIndex : 'email',
							filterField:true 
						},
						/*{
							text : 'Deleted',
							minWidth : 100,
							hidden:true,
						    //flex : 1,
							dataIndex : 'deleted'
						},*/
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
					store : '{setupBenefitGroupList}'
				},
				flex : 1
			}, {
				xtype : 'setup-benefitgroupform',
				region : 'south',
				url : 'benefitGroupController/saveOrUpdateBenefitGroup',
				flex : 3,
				maxHeight : 390,
				split : true,
				collapsible : true,
				hideCollapseTool : true,
				header : false,
				isCopyBtn : false,
				permissionType : 'CcBenefitGroup',
				reference : 'benefitGroupform'
			} ],
			listeners : {
				afterrender : 'afterViewRender'
			}
});