/**
 * Cost Code Search window view
 * 
 * @author kamal
 */

Ext.define(
				'CapsPay.view.setup.contractunionscheduleoccupations.CostCodeSearchWin',
				{
					extend : 'Ext.window.Window',
					layout : 'border',
					modal : true,
					autoShow : true,
					width : 500,
					height : 500,
					title : 'Cost Code Search',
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
							valueField : 'id',
							displayField : 'value',
							queryMode : 'local',
							/*
							 * bind : { store : '{costCodeSearchableFieldList}' },
							 */
							store : {
								fields : [ {
									name : 'id'
								}, {
									name : 'value'
								} ],
								data : [ {
									id : 'OCCCode',
									value : 'OCC Code'
								}, {
									id : 'Description',
									value : 'Description'
								} ]
							},
							value : 'OCCCode',
							forceSelection : true,
							width : '30%',
							maxWidth : 150,
							reference : 'costCodeSearchableFieldCmb'
						}, {
							xtype : 'textfield',
							margin : '0 0 0 10',
							width : '30%',
							maxWidth : 150,
							reference : 'costCodeSearchTf'
						}, {
							xtype : 'button',
							margin : '0 0 0 10',
							text : 'Submit'
						} ]
					}, {
						xtype : 'grid',
						flex : 1,
						autoScroll : true,
						// title : 'Cost Code Search',
						columns : [ {
							text : 'Contract',
							dataIndex : 'contract',
							flex : 1,
							minWidth : 150
						}, {
							text : 'Description',
							dataIndex : 'description',
							flex : 1,
							minWidth : 200
						}, {
							text : 'Occ Code',
							dataIndex : 'occCode',
							minWidth : 100
						} ],
						bind : {
							store : '{costCodeResultList}'
						}
					}

					]
				});