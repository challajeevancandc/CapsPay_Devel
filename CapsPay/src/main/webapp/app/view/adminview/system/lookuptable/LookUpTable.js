/**
 * this is the detail view of lookup table
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.system.lookuptable.LookUpTable',
				{
					extend : 'Ext.form.Panel',
					xtype : 'system-lookuptable',
					title : 'Lookup Table',
					requires : [
							'Ext.container.Container',
							'Ext.form.Panel',
							'CapsPay.view.adminview.system.lookuptable.LookUpTableModel',
							'CapsPay.view.adminview.system.lookuptable.LookUpTableController',
							'CapsPay.view.adminview.system.lookuptable.LookUpTableForm' ],
					controller : 'system-lookuptable-viewctrl',
					viewModel : {
						type : 'system-lookuptable-viewmodel'
					},
					// added property to get the grid object and form xtype
					// dynamically
					gridReference : 'lookUpTableGrid',
					formReference : 'lookUpTableForm',
					// End
					layout : {
						type : 'border',
						align : 'stretch',
						pack : 'start'
					},
					items : [ {
						xtype : 'customgrid',
						enableGridFilter : true,
						// this model name property is used to add column level
						// filter based upon model data type
						modelName : 'CapsPay.model.system.LookUpTable',
						region : 'center',
						reference : 'lookUpTableGrid',
						columns : [ {
							xtype : 'rownumberer',
							width : 40
						}, {
							text : 'LookUp Id',
							dataIndex : 'lookupId',
							minWidth : 100,
							hidden : true
						}, {
							text : 'Lookup Name',
							dataIndex : 'lookupName',
							minWidth : 200,
							flex : 1,
							filterField : true
						}, {
							text : 'Value',
							dataIndex : 'value',
							minWidth : 100,
							flex : 1,
							filterField : true
						}, {
							text : 'Value Number',
							dataIndex : 'valueNumber',
							minWidth : 120,
							filterField : true,
							renderer:  Ext.util.Format.numberRenderer('0.00')
						}, {
							text : 'Description',
							dataIndex : 'description',
							filterField : true,
							minWidth : 200,
							flex : 1
						}, {
							text : 'Update Count',
							dataIndex : 'updateCount',
							hidden : true,
							minWidth : 100,
							flex : 1
						}

						],
						bind : {
							store : '{systemLookUpTable}'
						},
						flex : 1.5,
						split : true
					}, {
						xtype : 'system-lookuptableform',
						url : 'lookupController/addLookupValue',
						region : 'south',
						flex : 1,
						split : true,
						collapsible : true,
						hideCollapseTool : true,
						header : false,
						permissionType : 'SuLookup',
						reference : 'lookUpTableForm'
					}

					]
				});