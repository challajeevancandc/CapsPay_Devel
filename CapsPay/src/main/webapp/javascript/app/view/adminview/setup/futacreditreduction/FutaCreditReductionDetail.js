/**
 * Admin's setup - Futa Credit Reduction detail view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.futacreditreduction.FutaCreditReductionDetail',
{
	extend : 'Ext.container.Container',
	xtype : 'setup-futacreditreductiondetail',
	title : 'FUTA Credit Reduction',
	requires : [
			'Ext.container.Container',
			'Ext.grid.filters.Filters',
			'CapsPay.view.adminview.setup.futacreditreduction.FutaCreditReductionDetailController',
			'CapsPay.view.adminview.setup.futacreditreduction.FutaCreditReductionDetailModel',
			'CapsPay.view.adminview.setup.futacreditreduction.FutaCreditReductionForm' ],
	controller : 'setup-futacreditreductiondetail-viewctrl',
	viewModel : {
		type : 'setup-futacreditreductiondetail-viewmodel'
	},
	// added property to get the grid object and form xtype
	// dynamically
	gridReference : 'futaCreditReductionGrid',
	formReference : 'futaCreditReductionForm',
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
				// this model name property is used to add column level filter based
				// upon model data type
				modelName : 'CapsPay.model.setup.FutaCreditReduction',
				titleText : 'FUTA Credit Reduction',
				reference : 'futaCreditReductionGrid',
				columns : [
						{
							xtype : 'rownumberer',
							width : 40
						},
						{
							text : 'Idfuta Credit Reduction Billing',
							hidden : true,
							minWidth : 300,
							//flex : 1,
							dataIndex : 'id'
						},
						{
							text : 'State',
							minWidth : 100,
							// flex : 1,
							dataIndex : 'state'
						},
						{
							text : 'Year',
							minWidth : 100,
							// flex : 1,
							dataIndex : 'year'
						},
						{
							text : 'Effective Date',
							minWidth : 200,
						    flex : 1,
							dataIndex : 'effectiveDate'
						}, {
							text : 'Rate',
							minWidth : 200,
							align:'right',
						    flex : 1,
							dataIndex : 'rate'
						}, {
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
					store : '{setupFutaCreditReductionList}'
				},
				flex : 1
			}, {
				xtype : 'setup-futacreditreductionform',
				region : 'south',
				url : 'futaCreditReductionController/saveOrUpdateFutaCreditReduction',
				flex : 2,
				maxHeight : 210,
				split : true,
				collapsible : true,
				hideCollapseTool : true,
				header : false,
				isCopyBtn : false,
				reference : 'futaCreditReductionForm'
			} ]
});