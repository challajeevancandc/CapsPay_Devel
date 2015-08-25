/**
 * this is the detail view of lookup table
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.system.lookuptbl.LookUpTblDetail',
				{
					extend : 'Ext.container.Container',
					xtype : 'system-lookuptbldetail',
					title : 'Lookup Table',
					requires : [
							'Ext.container.Container',
							'CapsPay.view.adminview.system.lookuptbl.LookUpTblDetailModel',
							'CapsPay.view.adminview.system.lookuptbl.LookUpTblDetailController',
							'CapsPay.view.adminview.system.lookuptbl.LookUpTblForm' ],
					controller : 'system-lookuptbl-viewctrl',
					viewModel : {
						type : 'system-lookuptbl-viewmodel'
					},
					// added property to get the grid object and form xtype
					// dynamically
					gridReference : 'lookupTblGrid',
					formReference : 'lookupTblform',
					// End
					layout : {
						type : 'border',
						align : 'stretch',
						pack : 'start'
					},
					items : [ {
						xtype : 'customgrid',
						// this model name property is used to add column level
						// filter based upon model data type
						modelName : 'CapsPay.model.system.LookUpTable',
						region : 'center',
						reference : 'lookupTblGrid',
						columns : [ {
							xtype : 'rownumberer',
							width : 40
						}, {
							text : 'IdLookUp',
							dataIndex : 'id',
							minWidth : 100,
							hidden : true
						}, {
							text : 'Lookup Name',
							dataIndex : 'lookupName',
							minWidth : 200,
							flex : 1
						}, {
							text : 'Value',
							dataIndex : 'value',
							minWidth : 100,
							flex : 1
						}, {
							text : 'Value Number',
							dataIndex : 'valueNumber',
							minWidth : 100,
							flex : 1
						}, {
							text : 'Description',
							dataIndex : 'description',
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
							store : '{systemLookUpTbls}'
						},
						flex : 1.5,
						split : true
					}, {
						xtype : 'system-lookuptblform',
						url : 'lookupController/addLookupValue',
						region : 'south',
						flex : 1,
						split : true,
						collapsible : true,
						hideCollapseTool : true,
						header : false,
						reference : 'lookupTblform'
					}

					]
				});