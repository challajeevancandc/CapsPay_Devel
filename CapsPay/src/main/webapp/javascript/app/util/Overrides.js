/**
 * Put all override into this file
 * 
 * @author kshahu
 */

Ext.define('CapsPay.util.Overrides',
				{
					singleton : true,
					constructor : function() {
						// override to add red asterisk symbol to indicate
						// required field
						Ext.override(Ext.form.field.Text,
										{
											initComponent : function() {
												var me = this;
												me.callParent();
												if (me.allowBlank === false) {
													me.afterLabelTextTpl = "<span class='required-cls'>*</span>";
												}
											}
										});
						// End

						Ext.override(Ext.grid.filters.Filters,
										{

											onCheckChange : function(item,
													value) {
												// Locking grids must lookup the
												// correct grid.
												var parentTable = this.isLocked ? item
														.up('tablepanel')
														: this.grid, filter = this
														.getMenuFilter(parentTable.headerCt);

												filter.setActive(value);

												// code modification to enable
												// or disable the clear filter
												// button
												var btn = this
														.findClearFilterBtn();
												if (this.grid.store
														.isFiltered()) {
													if (btn != null) {
														btn.enable();
													}
												} else {
													if (btn != null) {
														btn.disable();
													}
												}
												// eof clear filter button code

											},
											findClearFilterBtn : function() {

												var clearFilterBtn = null;
												// find tabpanel
												var tabPanel = Ext.ComponentQuery
														.query('#centerTabPanelItemId')[0];
												if (tabPanel.getActiveTab()
														|| tabPanel.items.items.length == 1) {
													// find the clear filter
													// button
													if (tabPanel.items.items.length == 1) {
														clearFilterBtn = Ext.ComponentQuery
																.query(
																		'button[text="Clear Filter"]',
																		tabPanel.items.items[0])[0];
													} else {
														clearFilterBtn = Ext.ComponentQuery
																.query(
																		'button[text="Clear Filter"]',
																		tabPanel
																				.getActiveTab())[0];
													}

													//clearFilterBtn.disable();
												}
												return clearFilterBtn;
											}

										});
						
						// override to remove the warning for fieldcontainer
						Ext.define('Ext.form.FieldContainer', {
						    override: 'Ext.form.FieldContainer',
						    compatibility: ['6.0.0'],
						    initRenderData: function() {
						        var me = this,
						            data = me.callSuper();
						        data.containerElCls = me.containerElCls;
						        data = Ext.applyIf(data, me.getLabelableRenderData());
						        data.tipAnchorTarget = me.id + '-containerEl';
						        return data;
						    }
						});
						
						//End  fieldcontainer

					}
				})