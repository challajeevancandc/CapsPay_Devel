/**
 * For Main's Batch Deduction-vendor search window
 * 
 * @author apuppala
 */

Ext.define(
				'CapsPay.view.mainview.batch.batchdeductions.BatchVendorSearchWindow',
				{
					extend : 'Ext.window.Window',
					requires : [
							'CapsPay.view.mainview.batch.batchdeductions.BatchVendorSearchWindowController',
							'CapsPay.view.mainview.batch.batchdeductions.BatchVendorSearchWindowModel' ],
					controller : 'batch-batchdeductions-batchvendorsearch-viewctrl',
					viewModel : {
						type : 'batch-batchdeductions-batchvendorsearch-viewmodel'
					},
					xtype : 'batchVendorSearchWindow',
					gridReference : 'batchVendorSearchGrid',
					layout : 'border',
					modal : true,
					autoShow : true,
					width : 800,
					height : 500,
					title : 'Agent Search',
					layout : {
						type : 'vbox',
						align : 'stretch',
						pack : 'start'
					},
					items : [ {
						xtype : 'fieldcontainer',
						layout : 'hbox',
						margin : 10,
						items : [ {
							xtype : 'combo',
							selectOnFocus : true,
							valueField : 'id',
							displayField : 'value',
							queryMode : 'local',
							bind : {
								store : '{vendorComboList}'
							},
							value : 'vendorNumber',
							forceSelection : true,
							width : '30%',
							maxWidth : 150,
							reference : 'vendorSearchableFieldCmb'
						}, {
							xtype : 'textfield',
							margin : '0 0 0 10',
							width : '30%',
							maxWidth : 150,
							name : 'vendorName',
							reference : 'txtVendorNumber',
							listeners : {
								specialkey : 'onEnterClick'
							}
						}, {
							xtype : 'button',
							margin : '0 0 0 10',
							text : 'Submit',
							handler : 'onVendorSearchBtnClick'
						} ]
					}, {
						xtype : 'grid',
						reference : 'batchVendorSearchGrid',
						modelName : 'CapsPay.model.common.Vendor',
						flex : 1,
						autoScroll : true,
						title : 'Vendor Search Results',
						columns : [ {
							xtype : 'rownumberer', 
							minWidth : 30
						}, {
							text : 'Vendor Id',
							dataIndex : 'vendorId',
							minWidth : 150,
							hidden : true
						}, {
							text : 'Vendor No',
							dataIndex : 'vendorNumber',
							flex : 1,
							minWidth : 150
						}, {
							text : 'Vendor Name',
							dataIndex : 'vendorName',
							flex : 1,
							minWidth : 150
						}, {
							text : 'Address',
							dataIndex : 'address1',
							flex : 1,
							minWidth : 150
						}, {
							text : 'City',
							dataIndex : 'city',
							flex : 1,
							minWidth : 150
						}, {
							text : 'State',
							dataIndex : 'state',
							flex : 1,
							minWidth : 150
						} ],
						bind : {
							store : '{vendorSearchList}'
						},
						listeners : {
							itemdblclick : 'onGridRecordSelect'
						}
					} ]
				});