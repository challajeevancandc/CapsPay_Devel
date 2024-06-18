Ext.define('CapsPay.view.adminview.rules.vacationaccrual.VacationAccrualForm',{
    extend : 'Ext.form.Panel',
    xtype: 'rules-vacationaccrualForm',
    requires:['CapsPay.view.adminview.rules.vacationaccrual.VacationAccrualController', 'CapsPay.view.adminview.rules.vacationaccrual.VacationAccuralModel', 'Ext.grid.plugin.RowExpander'],
    viewModel: {
        type: 'rules-vacationaccrual-viewmodel'
    },
    fieldDefaults : {
        labelSeparator : '',
        anchor : '100%'
    },
    items : [{
        xtype : 'grid',
        scrollable : true,
        border: true,
        resizable: true,
        width: '100%',
        overflowY: 'auto',
        minHeight: 200,
        reference : 'vacationAccrualGrid',
        plugins: [{
            ptype: 'rowexpander',
            rowBodyTpl : '<div class="worklist-history-rowexpander"></div>',
            expandOnDblClick: false,
            toggleRow : function (rowIdx, record) {
                // make a db call here to get the data
                var rowNode = this.view.getNode(rowIdx),
                row = Ext.get(rowNode),
                nextBd = Ext.get(row).down(this.rowBodyTrSelector),
                hiddenCls = this.rowBodyHiddenCls,
                record = this.view.getRecord(rowNode);
                grid = this.getCmp();
                var templateBody = Ext.get(row).down('.worklist-history-rowexpander');
                templateBody.id = 'workList_HistoryGrid_Row-' + record.get('batchId');
                if (row.hasCls(this.rowCollapsedCls)) {
                    row.removeCls(this.rowCollapsedCls);
                    nextBd.removeCls(hiddenCls);
                    if (grid.getStore().getAt(rowIdx).dirty && rowNode.isDirty != undefined && !rowNode.isDirty) {
                        rowNode.isDirty = true;
                        delete rowNode.grid;
                    } else if (!grid.getStore().getAt(rowIdx).dirty && rowNode.isDirty != undefined && rowNode.isDirty) {
                        delete rowNode.isDirty;
                        delete rowNode.grid;
                    }
                    // if condition to check if the employee has any data(Num. Of Records from the db call made above)
                    if (rowNode.grid == undefined) {
                        var grid1 = Ext.create('Ext.grid.Panel', {
                            renderTo: templateBody,
                            requires: ['CapsPay.model.eor.WorkListHistory'],
                            enableColumnHide: false,
                            columnLines: false,
                            border: true,
                            width: '70%',
                            autoHeight: true,
                            frame: false,
                            overflowY: 'auto',
                            columns: [{
                                text: 'A',
                                dataIndex: 'a',
                                flex: 1
                            }, {
                                text: 'B',
                                dataIndex: 'b',
                                flex: 1
                            }, {
                                text: 'C',
                                dataIndex: 'c',
                                flex: 1
                            }, {
                                text: 'D',
                                dataIndex: 'd',
                                flex: 1
                            }, {
                                text: 'E',
                                dataIndex: 'e',
                                flex: 1
                            }],
                            store: {
                                data: [
                                    {a: '1', b: '2', c: '3', d: '4', e: '5'},
                                    {a: '1', b: '2', c: '3', d: '4', e: '5'}
                                ],
                            }
                        });
                        rowNode.grid = grid1;
                        if (grid.getStore().getAt(rowIdx).dirty) {
                            rowNode.isDirty = true;
                        } else {
                            rowNode.isDirty = false;
                        }
                        grid1.getEl().swallowEvent(['mousedown', 'mouseup', 'contextmenu', 'mouseover', 'mouseout',
                            'mousemove', 'click', 'dblclick', 'focus', 'focusenter', 'focuschange']);
                        //else block to display not data found message
                    }
                }else{
                    row.addCls(this.rowCollapsedCls);
                    nextBd.addCls(this.rowBodyHiddenCls);
                }

            }
        }],
        columns : [{
            text : 'SSN',
            dataIndex : 'maskedSSN',
            flex : 1
        },{
            text : 'First Name',
            dataIndex : 'firstName',
            flex : 1
        },{
            text : 'Last Name',
            dataIndex : 'lastName',
            flex : 1
        },{
            text : 'Employee Type',
            dataIndex : 'employeeType',
            flex : 1
        },{
            text : 'Hire Date',
            dataIndex : 'hireDate',
            flex : 1
        }],
        store:{
            data: [
                {maskedSSN: 'XXX-XXX-7890', firstName: 'Abc', lastName: 'pqr', employeeType: 'Full Time', hireDate: '01/01/2015'},
                {maskedSSN: 'XXX-XXX-1723', firstName: 'Def', lastName: 'stv', employeeType: 'Part Time ', hireDate: '01/01/2015'},
                {maskedSSN: 'XXX-XXX-1723', firstName: 'ghi', lastName: 'uwx', employeeType: 'Full Time', hireDate: '01/01/2015'},
                {maskedSSN: 'XXX-XXX-1723', firstName: 'jkl', lastName: 'yza', employeeType: 'Part Time ', hireDate: '01/01/2015'},
                {maskedSSN: 'XXX-XXX-1723', firstName: 'mno', lastName: 'bcd', employeeType: 'Full Time', hireDate: '01/01/2015'},
                {maskedSSN: 'XXX-XXX-1723', firstName: 'pqr', lastName: 'efg', employeeType: 'Part Time ', hireDate: '01/01/2015'},
                {maskedSSN: 'XXX-XXX-1723', firstName: 'stu', lastName: 'hij', employeeType: 'Full Time', hireDate: '01/01/2015'},
                {maskedSSN: 'XXX-XXX-1723', firstName: 'vwx', lastName: 'klm', employeeType: 'Part Time ', hireDate: '01/01/2015'},
                {maskedSSN: 'XXX-XXX-1723', firstName: 'yza', lastName: 'nop', employeeType: 'Full Time', hireDate: '01/01/2015'},
                {maskedSSN: 'XXX-XXX-1723', firstName: 'bcd', lastName: 'qrs', employeeType: 'Part Time ', hireDate: '01/01/2015'},
                {maskedSSN: 'XXX-XXX-1723', firstName: 'efg', lastName: 'tuv', employeeType: 'Full Time', hireDate: '01/01/2015'},
                {maskedSSN: 'XXX-XXX-1723', firstName: 'hij', lastName: 'wxy', employeeType: 'Part Time ', hireDate: '01/01/2015'},
                {maskedSSN: 'XXX-XXX-7890', firstName: 'Abc', lastName: 'pqr', employeeType: 'Full Time', hireDate: '01/01/2015'},
                {maskedSSN: 'XXX-XXX-1723', firstName: 'Def', lastName: 'stv', employeeType: 'Part Time ', hireDate: '01/01/2015'},
                {maskedSSN: 'XXX-XXX-1723', firstName: 'ghi', lastName: 'uwx', employeeType: 'Full Time', hireDate: '01/01/2015'},
                {maskedSSN: 'XXX-XXX-1723', firstName: 'jkl', lastName: 'yza', employeeType: 'Part Time ', hireDate: '01/01/2015'},
                {maskedSSN: 'XXX-XXX-1723', firstName: 'mno', lastName: 'bcd', employeeType: 'Full Time', hireDate: '01/01/2015'},
                {maskedSSN: 'XXX-XXX-1723', firstName: 'pqr', lastName: 'efg', employeeType: 'Part Time ', hireDate: '01/01/2015'},
                {maskedSSN: 'XXX-XXX-1723', firstName: 'stu', lastName: 'hij', employeeType: 'Full Time', hireDate: '01/01/2015'},
                {maskedSSN: 'XXX-XXX-1723', firstName: 'vwx', lastName: 'klm', employeeType: 'Part Time ', hireDate: '01/01/2015'},
                {maskedSSN: 'XXX-XXX-1723', firstName: 'yza', lastName: 'nop', employeeType: 'Full Time', hireDate: '01/01/2015'},
                {maskedSSN: 'XXX-XXX-1723', firstName: 'bcd', lastName: 'qrs', employeeType: 'Part Time ', hireDate: '01/01/2015'},
                {maskedSSN: 'XXX-XXX-1723', firstName: 'efg', lastName: 'tuv', employeeType: 'Full Time', hireDate: '01/01/2015'},
                {maskedSSN: 'XXX-XXX-1723', firstName: 'hij', lastName: 'wxy', employeeType: 'Part Time ', hireDate: '01/01/2015'},

            ],
        },
    }]
});
