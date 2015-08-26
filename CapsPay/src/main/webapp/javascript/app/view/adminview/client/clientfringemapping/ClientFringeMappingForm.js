/**
 * Client - Client Fringe Mapping form view .
 * 
 * @author kshahu
 */

Ext
		.define(
				'CapsPay.view.adminview.client.clientfringemapping.ClientFringeMappingForm',
				{
					extend : 'CapsPay.view.common.CustomForm',
					requires : [ 'CapsPay.view.common.CustomForm' ],
					xtype : 'client-clientfringemappingform',
					bodyPadding : '20 10 20 10',
					autoScroll : true,
					layout : {
						type : 'anchor',
						align : 'stretch',
						pack : 'start'
					},
					fieldDefaults :{
						labelSeparator : ''
					},
					defaults : {
						labelWidth : 90,
						anchor : '100%'
//						maxWidth : 700
					},
					items : [
							/* hidden field is used to save the form */
							{
								xtype : 'customtextfield',
								fieldLabel : 'Idfr Fringe Mapping',
								hidden : true,
								name : 'id'
							},
							{
								xtype : 'customtextfield',
								fieldLabel : 'UpdateCount',
								hidden : true,
								name : 'updateCount'
							},
							/* eof the hidden field */
							{
								xtype : 'combo',
								selectOnFocus : true,
								fieldLabel : 'Fringe Line',
								bind : {
									store : '{fringeLineList}'
								},
								listConfig : {
									minWidth : 300
								},
								maxWidth : 400,
								allowBlank : false,
								forceSelection : true,
								valueField : 'idFringeLine',
								displayField : 'fringeName',
								queryMode : 'local',
								name : 'idFringeLine'
							},
							{
								xtype : 'combo',
								selectOnFocus : true,
								fieldLabel : 'Day Keys',
								bind : {
									store : '{dayKeyList}'
								},
								listConfig : {
									minWidth : 400
								},
								maxWidth : 400,
								allowBlank : false,
								forceSelection : true,
								valueField : 'dayKey',
								displayField : 'name',
								queryMode : 'local',
								name : 'dayKey',
								listeners : {
									select : 'onDayKeySelect'
								}
							},

							
							{
								xtype : 'container',
								defaults : {
									padding : '10 0 0 0'
								},
								layout : {
									type : 'column',
									pack : 'start'
								},
								defaults:{
									hidden:false
								},
								items : [ {
									// columnWidth:.25,
									xtype : 'displayfield',
									fieldLabel : 'Range',
//									labelStyle : 'visibility:hidden',
									labelWidth : 90
								}, {
									columnWidth : .08,
									xtype : 'label',
									text : 'Tk1'
								}, {
									columnWidth : .08,
									xtype : 'label',
									margin : '0 0 0 5',
									text : 'Tk2'
								}, {
									columnWidth : .08,
									xtype : 'label',
									margin : '0 0 0 5',
									text : 'Tk3'
								}, {
									columnWidth : .08,
									xtype : 'label',
									margin : '0 0 0 5',
									text : 'Tk4'
								}, {
									columnWidth : .08,
									xtype : 'label',
									margin : '0 0 0 5',
									text : 'Tk5'
								}, {
									columnWidth : .08,
									xtype : 'label',
									margin : '0 0 0 5',
									text : 'Tk6'
								}, {
									columnWidth : .08,
									xtype : 'label',
									margin : '0 0 0 5',
									text : 'Tk7'
								}, {
									columnWidth : .08,
									xtype : 'label',
									margin : '0 0 0 5',
									text : 'Tk8'
								}, {
									columnWidth : .08,
									xtype : 'label',
									margin : '0 0 0 5',
									text : 'Tk9'
								}, {
									columnWidth : .08,
									xtype : 'label',
									margin : '0 0 0 5',
									text : 'Tk10'
								}]
							},
							{
								xtype : 'container',
								defaults : {
//									padding : '0 0 0 10'
								},
								layout : {
									type : 'column',
									pack : 'start'
								},
								defaults:{
									hidden:false
								},
								items : [ {
									// columnWidth:.10,
									xtype : 'displayfield',
									fieldLabel : 'From',
									labelWidth : 90
								}, {
									columnWidth : .08,
									xtype : 'numberfield',
									hideTrigger : true,
//									padding : '0 0 0 5',
									maxLength : 6,
									name : ''
								}, {
									columnWidth : .08,
									xtype : 'numberfield',
									hideTrigger : true,
									padding : '0 0 0 5',
									maxLength : 6,
									name : ''
								},{
									columnWidth : .08,
									xtype : 'numberfield',
									hideTrigger : true,
									padding : '0 0 0 5',
									maxLength : 6,
									name : ''
								},{
									columnWidth : .08,
									xtype : 'numberfield',
									hideTrigger : true,
									padding : '0 0 0 5',
									maxLength : 6,
									name : ''
								},{
									columnWidth : .08,
									xtype : 'numberfield',
									hideTrigger : true,
									padding : '0 0 0 5',
									maxLength : 6,
									name : ''
								},{
									columnWidth : .08,
									xtype : 'numberfield',
									hideTrigger : true,
									padding : '0 0 0 5',
									maxLength : 6,
									name : ''
								},{
									columnWidth : .08,
									xtype : 'numberfield',
									hideTrigger : true,
									padding : '0 0 0 5',
									maxLength : 6,
									name : ''
								},{
									columnWidth : .08,
									xtype : 'numberfield',
									hideTrigger : true,
									padding : '0 0 0 5',
									maxLength : 6,
									name : ''
								},{
									columnWidth : .08,
									xtype : 'numberfield',
									hideTrigger : true,
									padding : '0 0 0 5',
									maxLength : 6,
									name : ''
								},{
									columnWidth : .08,
									xtype : 'numberfield',
									hideTrigger : true,
									padding : '0 0 0 5',
									maxLength : 6,
									name : ''
								}]
							},
							{
								xtype : 'container',
								defaults : {
//									padding : '0 0 0 10'
								},
								layout : {
									type : 'column',
									pack : 'start'
								},
								defaults:{
									hidden:false
								},
								items : [ {
									// columnWidth:.10,
									xtype : 'displayfield',
									fieldLabel : 'To',
									labelWidth : 90
								}, {
									columnWidth : .08,
									xtype : 'numberfield',
									hideTrigger : true,
//									padding : '0 0 0 5',
									maxLength : 6,
									name : ''
								}, {
									columnWidth : .08,
									xtype : 'numberfield',
									hideTrigger : true,
									padding : '0 0 0 5',
									maxLength : 6,
									name : ''
								},{
									columnWidth : .08,
									xtype : 'numberfield',
									hideTrigger : true,
									padding : '0 0 0 5',
									maxLength : 6,
									name : ''
								},{
									columnWidth : .08,
									xtype : 'numberfield',
									hideTrigger : true,
									padding : '0 0 0 5',
									maxLength : 6,
									name : ''
								},{
									columnWidth : .08,
									xtype : 'numberfield',
									hideTrigger : true,
									padding : '0 0 0 5',
									maxLength : 6,
									name : ''
								},{
									columnWidth : .08,
									xtype : 'numberfield',
									hideTrigger : true,
									padding : '0 0 0 5',
									maxLength : 6,
									name : ''
								},{
									columnWidth : .08,
									xtype : 'numberfield',
									hideTrigger : true,
									padding : '0 0 0 5',
									maxLength : 6,
									name : ''
								},{
									columnWidth : .08,
									xtype : 'numberfield',
									hideTrigger : true,
									padding : '0 0 0 5',
									maxLength : 6,
									name : ''
								},{
									columnWidth : .08,
									xtype : 'numberfield',
									hideTrigger : true,
									padding : '0 0 0 5',
									maxLength : 6,
									name : ''
								},{
									columnWidth : .08,
									xtype : 'numberfield',
									hideTrigger : true,
									padding : '0 0 0 5',
									maxLength : 6,
									name : ''
								}]
							},
							{
								xtype : 'combo',
								selectOnFocus : true,
								fieldLabel : 'MapType',
								bind : {
									store : '{mapTypeList}'
								},
								listConfig : {
									minWidth : 400
								},
								maxWidth : 400,
								padding : '5 0 0 0',
								allowBlank : false,
								forceSelection : true,
								valueField : 'mapType',
								displayField : 'name',
								queryMode : 'local',
								name : 'mapType',
								listeners : {
									select : 'onMapTypeSelect'
								}
							},
							{
								xtype : 'container',
								defaults : {
									padding : '10 0 0 0'
								},
								layout : {
									type : 'column',
									pack : 'start'
								},
								defaults:{
									hidden:false
								},
								items : [ {
									// columnWidth:.25,
									xtype : 'displayfield',
									fieldLabel : 'Blank',
									labelStyle : 'visibility:hidden',
									labelWidth : 90
								}, {
									columnWidth : .08,
									xtype : 'label',
									text : 'Tk1'
								}, {
									columnWidth : .08,
									xtype : 'label',
									margin : '0 0 0 5',
									text : 'Tk2'
								}, {
									columnWidth : .08,
									xtype : 'label',
									margin : '0 0 0 5',
									text : 'Tk3'
								}, {
									columnWidth : .08,
									xtype : 'label',
									margin : '0 0 0 5',
									text : 'Tk4'
								}, {
									columnWidth : .08,
									xtype : 'label',
									margin : '0 0 0 5',
									text : 'Tk5'
								}, {
									columnWidth : .08,
									xtype : 'label',
									margin : '0 0 0 5',
									text : 'Tk6'
								}, {
									columnWidth : .08,
									xtype : 'label',
									margin : '0 0 0 5',
									text : 'Tk7'
								}, {
									columnWidth : .08,
									xtype : 'label',
									margin : '0 0 0 5',
									text : 'Tk8'
								}, {
									columnWidth : .08,
									xtype : 'label',
									margin : '0 0 0 5',
									text : 'Tk9'
								}, {
									columnWidth : .08,
									xtype : 'label',
									margin : '0 0 0 5',
									text : 'Tk10'
								}]
							},
							{
								xtype : 'container',
								defaults : {
//									padding : '0 0 0 10'
								},
								defaults:{
									hidden:false
								},
								layout : {
									type : 'column',
									pack : 'start'
								},
								items : [ {
									// columnWidth:.10,
									xtype : 'displayfield',
									fieldLabel : 'Value',
									labelWidth : 90
								}, {
									columnWidth : .08,
									xtype : 'numberfield',
									hideTrigger : true,
//									padding : '0 0 0 5',
									maxLength : 6,
									name : ''
								}, {
									columnWidth : .08,
									xtype : 'numberfield',
									hideTrigger : true,
									padding : '0 0 0 5',
									maxLength : 6,
									name : ''
								},{
									columnWidth : .08,
									xtype : 'numberfield',
									hideTrigger : true,
									padding : '0 0 0 5',
									maxLength : 6,
									name : ''
								},{
									columnWidth : .08,
									xtype : 'numberfield',
									hideTrigger : true,
									padding : '0 0 0 5',
									maxLength : 6,
									name : ''
								},{
									columnWidth : .08,
									xtype : 'numberfield',
									hideTrigger : true,
									padding : '0 0 0 5',
									maxLength : 6,
									name : ''
								},{
									columnWidth : .08,
									xtype : 'numberfield',
									hideTrigger : true,
									padding : '0 0 0 5',
									maxLength : 6,
									name : ''
								},{
									columnWidth : .08,
									xtype : 'numberfield',
									hideTrigger : true,
									padding : '0 0 0 5',
									maxLength : 6,
									name : ''
								},{
									columnWidth : .08,
									xtype : 'numberfield',
									hideTrigger : true,
									padding : '0 0 0 5',
									maxLength : 6,
									name : ''
								},{
									columnWidth : .08,
									xtype : 'numberfield',
									hideTrigger : true,
									padding : '0 0 0 5',
									maxLength : 6,
									name : ''
								},{
									columnWidth : .08,
									xtype : 'numberfield',
									hideTrigger : true,
									padding : '0 0 0 5',
									maxLength : 6,
									name : ''
								}]
							},
							{
								xtype : 'container',
								layout : 'hbox',
								padding : '5 5 0 0',
								items : [ {
									xtype : 'displayfield',
									fieldLabel : 'Last updated By'
								}, {
									xtype : 'displayfield',
									name : 'updateUser'
								}, {
									xtype : 'displayfield',
									labelSeparator : '',
									margin : '0 0 0 10',
									labelWidth : 15,
									fieldLabel : ' @ '
								}, {
									xtype : 'displayfield',
									margin : '0 0 0 10',
									name : 'updateDatetime'
								} ]
							} ]

				});