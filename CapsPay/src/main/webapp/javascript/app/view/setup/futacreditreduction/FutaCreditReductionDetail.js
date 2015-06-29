/**
 * Admin's setup - Futa Credit Reduction detail view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.setup.futacreditreduction.FutaCreditReductionDetail',
				{
					extend : 'Ext.container.Container',
					xtype : 'setup-futacreditreductiondetail',
					title : 'FUTA Credit Reduction',
					requires : [
							'Ext.container.Container',
							'Ext.grid.filters.Filters',
							'CapsPay.view.setup.futacreditreduction.FutaCreditReductionDetailController',
							'CapsPay.view.setup.futacreditreduction.FutaCreditReductionDetailModel',
							'CapsPay.view.setup.futacreditreduction.FutaCreditReductionForm' ],
					controller : 'setupfutacreditreductiondetailctrl',
					viewModel : {
						type : 'setupfutacreditreductiondetailviewmodel'
					},
					// added property to get the grid object and form xtype
					// dynamically
					gridObjXtype : 'customgrid',
					formObjXtype : 'setupfutacreditreductionform',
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
											renderer : Ext.util.Format
													.dateRenderer(Helper
															.getDefaultDateFormat()),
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
											dataIndex : 'updateDateTime'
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
								flex : 1,
								listeners : {
									itemclick : 'onFutaCreditReductionSelect'
								}
							}, {
								xtype : 'setupfutacreditreductionform',
								region : 'south',
								url : '',
								flex : 1,
								split : true,
								collapsible : true,
								hideCollapseTool : true,
								header : false,
								isCopyBtn : false,
								reference : 'setupfutacreditreductionform'
							} ]
				});