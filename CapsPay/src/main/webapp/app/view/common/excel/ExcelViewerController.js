Ext.define('CapsPay.view.common.excel.ExcelViewerController', {
    extend: "Ext.app.ViewController",
    alias: "controller.excelviewer",

    onAfterRender: function (panel) {
        var me = this;
        var fileUrl = panel.fileUrl;

        if (!fileUrl) {
            Ext.Msg.alert("Error", "No file URL provided.");
            return;
        }

        fetch(fileUrl)
            .then(function (res) {
                return res.arrayBuffer();
            })
            .then(function (arrayBuffer) {
                var workbook = XLSX.read(arrayBuffer, { type: "array" });

                // Gather all sheets into an array
                var sheetsData = workbook.SheetNames.map(function (sheetName) {
                    var worksheet = workbook.Sheets[sheetName];
                    var ref = worksheet['!ref'];
                    if (!ref) {
                        return { name: sheetName, data: [] };
                    }

                    var range = XLSX.utils.decode_range(ref);
                    var sheetData = [];

                    for (var rowNum = range.s.r; rowNum <= range.e.r; rowNum++) {
                        var row = [];
                        for (var colNum = range.s.c; colNum <= range.e.c; colNum++) {
                            var cellAddress = XLSX.utils.encode_cell({ r: rowNum, c: colNum });
                            var cell = worksheet[cellAddress];
                            // Replace optional chaining and nullish coalescing with ES5 conditional checks
                            var value = (cell && typeof cell.w !== "undefined") ? cell.w : null;
                            row.push(value);
                        }
                        sheetData.push(row);
                    }

                    return {
                        name: sheetName,
                        data: sheetData
                    };
                });

                Ext.defer(function () { me.loadAllSheets(sheetsData); }, 100);
            })
            .catch(function (err) {
                Ext.Msg.alert("Error", "Failed to load Excel file: " + err.message);
            });
    },

    loadAllSheets: function (sheetsData) {
        var tabPanel = this.lookupReference("sheetsTabPanel");

        sheetsData.forEach(function (sheet) {
            var gridConfig = this.createGridFromSheet(sheet.data);
            tabPanel.add({
                xtype: "grid",
                title: sheet.name,
                store: gridConfig.store,
                columns: gridConfig.columns
            });
        }, this);

        // In ExtJS, MixedCollection has getCount(); length may be undefined across versions.
        if (tabPanel.items && typeof tabPanel.items.getCount === "function" && tabPanel.items.getCount() > 0) {
            tabPanel.setActiveTab(0);
        }
    },

    createGridFromSheet: function (sheetData) {
        if (!sheetData || sheetData.length === 0) {
            return { store: Ext.create("Ext.data.Store"), columns: [] };
        }

        var maxCols = sheetData.reduce(function (max, row) {
            return Math.max(max, row.length);
        }, 0);

        function getExcelColumnName(index) {
            var name = "";
            while (index >= 0) {
                name = String.fromCharCode((index % 26) + 65) + name;
                index = Math.floor(index / 26) - 1;
            }
            return name;
        }

        // Columns (A, B, C…)
        var columns = [];
        for (var i = 0; i < maxCols; i++) {
            columns.push({
                text: getExcelColumnName(i),
                dataIndex: "col" + i,
                width: 160
            });
        }

        // Data mapping
        var data = sheetData.map(function (row) {
            var record = {};
            for (var j = 0; j < maxCols; j++) {
                record["col" + j] = (typeof row[j] !== "undefined") ? row[j] : null;
            }
            return record;
        });

        var store = Ext.create("Ext.data.Store", {
            fields: columns.map(function (col) { return col.dataIndex; }),
            data: data
        });

        // No object-literal shorthand in ES5 targets
        return { store: store, columns: columns };
    }
});