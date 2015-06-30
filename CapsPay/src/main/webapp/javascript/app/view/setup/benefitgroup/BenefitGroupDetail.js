/**
 * Admin's setup - Benefit Group detail view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.setup.benefitgroup.BenefitGroupDetail',
				{
					extend : 'Ext.container.Container',
					xtype : 'setup-benefitgroupdetail',
					title : 'Benefit Group',
					requires : [
							'Ext.container.Container',
							'Ext.grid.filters.Filters',
							'CapsPay.view.setup.benefitgroup.BenefitGroupDetailController',
							'CapsPay.view.setup.benefitgroup.BenefitGroupDetailModel',
							'CapsPay.view.setup.benefitgroup.BenefitGroupForm' ],
					controller : 'setupbenefitgroupdetailctrl',
					viewModel : {
						type : 'setupbenefitgroupdetailviewmodel'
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
								titleText : 'Benefit Group',
								reference : 'benefitGroupGrid',
								columns : [
										{
											xtype : 'rownumberer',
											width : 40
										},
										{
											text : 'Idbenefit Group',
											hidden : true,
											minWidth : 200,
											//flex : 1,
											dataIndex : 'id'
										},
										{
											text : 'Benefit Group',
											minWidth : 200,
											// flex : 1,
											dataIndex : 'benefitGroup'
										},
										{
											text : 'Description',
											minWidth : 400,
										    flex : 1,
											dataIndex : 'description'
										},
										{
											text : 'Address 1',
											minWidth : 100,
											hidden:true,
										    //flex : 1,
											dataIndex : 'address1'
										},
										{
											text : 'Address 2',
											minWidth : 100,
											hidden:true,
										    //flex : 1,
											dataIndex : 'address2'
										},
										{
											text : 'City',
											minWidth : 100,
											hidden:true,
										    //flex : 1,
											dataIndex : 'city'
										},
										{
											text : 'State',
											minWidth : 100,
											hidden:true,
										    //flex : 1,
											dataIndex : 'state'
										},
										{
											text : 'Zip',
											minWidth : 100,
											hidden:true,
										    //flex : 1,
											dataIndex : 'zip'
										},
										{
											text : 'Country',
											minWidth : 100,
											hidden:true,
										    //flex : 1,
											dataIndex : 'country'
										},
										{
											text : 'Phone 1',
											minWidth : 100,
											hidden:true,
										    //flex : 1,
											dataIndex : 'phone1'
										},
										{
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
										},
										{
											text : 'Email',
											minWidth : 100,
											hidden:true,
										    //flex : 1,
											dataIndex : 'email'
										},
										{
											text : 'Deleted',
											minWidth : 100,
											hidden:true,
										    //flex : 1,
											dataIndex : 'deleted'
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
											dataIndex : 'updateDateTime'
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
								flex : 1,
								listeners : {
									itemclick : 'onGridRecordSelect'
								}
							}, {
								xtype : 'setupbenefitgroupform',
								region : 'south',
								url : '',
								flex : 1,
								split : true,
								collapsible : true,
								hideCollapseTool : true,
								header : false,
								isCopyBtn : false,
								reference : 'benefitGroupform'
							} ]
				});