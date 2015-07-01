/**
 * Admin's setup - Over Head Type detail view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.setup.overheadtype.OverHeadTypeDetail',
				{
					extend : 'Ext.container.Container',
					xtype : 'setup-overheadtypedetail',
					title : 'Overhead Type',
					requires : [
							'Ext.container.Container',
							'Ext.grid.filters.Filters',
							'CapsPay.view.setup.overheadtype.OverHeadTypeDetailController',
							'CapsPay.view.setup.overheadtype.OverHeadTypeDetailModel',
							'CapsPay.view.setup.overheadtype.OverHeadTypeForm' ],
					controller : 'setupoverheadtypedetailctrl',
					viewModel : {
						type : 'setupoverheadtypedetailviewmodel'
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
								titleText : 'Overhead Type',
								reference : 'overheadTypeGrid',
								columns : [
										{
											xtype : 'rownumberer',
											width : 40
										},
										{
											text : 'Idoverhead Type',
											hidden : true,
											minWidth : 200,
											//flex : 1,
											dataIndex : 'id'
										},
										{
											text : 'Overhead Type',
											minWidth : 200,
											// flex : 1,
											dataIndex : 'overheadType'
										},
										{
											text : 'Description',
											minWidth : 350,
										    flex : 1,
											dataIndex : 'description'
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
									store : '{setupOverheadTypeList}'
								},
								flex : 1,
								listeners : {
									itemclick : 'onGridRecordSelect'
								}
							}, {
								xtype : 'setupoverheadtypeform',
								region : 'south',
								url : 'overheadTypeController/saveOrUpdateOverheadType',
								flex : 1,
								split : true,
								collapsible : true,
								hideCollapseTool : true,
								header : false,
								isCopyBtn : false,
								reference : 'overheadTypeForm'
							} ]
				});