/**
 * Admin's setup - Futa Credit Reduction detail view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.futacreditreduction.FutaCreditReduction',
{
	extend : 'Ext.container.Container',
	xtype : 'setup-futacreditreduction',
	title : 'FUTA Credit Reduction',
	requires : [
			'Ext.container.Container',
			'Ext.grid.filters.Filters',
			'CapsPay.view.adminview.setup.futacreditreduction.FutaCreditReductionController',
			'CapsPay.view.adminview.setup.futacreditreduction.FutaCreditReductionModel',
			'CapsPay.view.adminview.setup.futacreditreduction.FutaCreditReductionForm' ],
	controller : 'setup-futacreditreduction-viewctrl',
	viewModel : {
		type : 'setup-futacreditreduction-viewmodel'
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
				enableGridFilter : true,
				// this model name property is used to add column level filter based
				// upon model data type
				modelName : 'CapsPay.model.setup.FutaCreditReduction',
				reference : 'futaCreditReductionGrid',
				columns : [
						{
							xtype : 'rownumberer',
							resizable : true,
							minWidth : 45
						},
						{
							text : 'Futa Credit Reduction Billing Id',
							hidden : true,
							minWidth : 300,
							//flex : 1,
							dataIndex : 'futaCreditReductionBillingId'
						},
						{
							text : 'State',
							minWidth : 100,
							// flex : 1,
							dataIndex : 'state',
							filterField:true 
						},
						{
							text : 'Year',
							minWidth : 100,
							// flex : 1,
							dataIndex : 'year',
							filterField:true 
						},
						{
							text : 'Effective Date',
							dataIndex : 'effectiveDate',
							minWidth : 200,
							flex : 1,
							filterField : true 
						}, {
							text : 'Rate',
							minWidth : 200,
							align:'right',
						    flex : 1,
							dataIndex : 'rate',
							renderer:  Ext.util.Format.numberRenderer('0.000000'),
							filterField:true 
							/*renderer : function(value){
								if(value != undefined && value != null){
									return parseFloat(value).toFixed(4);
								}
							}*/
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
				permissionType : 'PrFutaCreditReductionBilling',
				reference : 'futaCreditReductionForm'
			} ]
});