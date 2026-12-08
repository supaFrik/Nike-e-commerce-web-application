package vn.demo.nike.features.export.core;

import org.apache.poi.ss.usermodel.*;
import org.apache.poi.xssf.streaming.SXSSFSheet;
import org.apache.poi.xssf.streaming.SXSSFWorkbook;
import org.apache.poi.xssf.usermodel.XSSFCellStyle;
import org.apache.poi.xssf.usermodel.XSSFColor;

import java.io.IOException;
import java.io.OutputStream;
import java.math.BigDecimal;

/**
 * Low-memory SXSSFWorkbook factory (window = 100 rows) with standardized Nike Direct styles.
 * Safe for 4GB RAM production servers; always disposes temporary spill files.
 */
public final class ExcelWorkbookFactory {

    public static final int STREAMING_ROW_WINDOW = 100;
    public static final int MAX_SYNC_ROWS = 10_000;
    public static final String XLSX_CONTENT_TYPE =
            "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet";

    private ExcelWorkbookFactory() {
    }

    public static SXSSFWorkbook createStreamingWorkbook() {
        SXSSFWorkbook workbook = new SXSSFWorkbook(STREAMING_ROW_WINDOW);
        workbook.setCompressTempFiles(true);
        return workbook;
    }

    public static Styles createStyles(SXSSFWorkbook workbook) {
        DataFormat dataFormat = workbook.createDataFormat();

        Font headerFont = workbook.createFont();
        headerFont.setFontName("Arial");
        headerFont.setBold(true);
        headerFont.setFontHeightInPoints((short) 10);
        headerFont.setColor(IndexedColors.WHITE.getIndex());

        CellStyle headerStyle = workbook.createCellStyle();
        if (headerStyle instanceof XSSFCellStyle xssf) {
            xssf.setFillForegroundColor(new XSSFColor(new byte[]{0x11, 0x11, 0x11}, null));
        } else {
            headerStyle.setFillForegroundColor(IndexedColors.BLACK.getIndex());
        }
        headerStyle.setFillPattern(FillPatternType.SOLID_FOREGROUND);
        headerStyle.setFont(headerFont);
        headerStyle.setAlignment(HorizontalAlignment.LEFT);
        headerStyle.setVerticalAlignment(VerticalAlignment.CENTER);
        headerStyle.setWrapText(true);
        applyThinBorders(headerStyle, IndexedColors.GREY_80_PERCENT.getIndex());

        Font titleFont = workbook.createFont();
        titleFont.setFontName("Arial");
        titleFont.setBold(true);
        titleFont.setFontHeightInPoints((short) 12);

        CellStyle titleStyle = workbook.createCellStyle();
        titleStyle.setFont(titleFont);
        titleStyle.setVerticalAlignment(VerticalAlignment.CENTER);

        Font bodyFont = workbook.createFont();
        bodyFont.setFontName("Arial");
        bodyFont.setFontHeightInPoints((short) 10);

        CellStyle textStyle = workbook.createCellStyle();
        textStyle.setFont(bodyFont);
        textStyle.setVerticalAlignment(VerticalAlignment.CENTER);
        applyThinBorders(textStyle, IndexedColors.GREY_25_PERCENT.getIndex());

        CellStyle intStyle = workbook.createCellStyle();
        intStyle.cloneStyleFrom(textStyle);
        intStyle.setAlignment(HorizontalAlignment.RIGHT);
        intStyle.setDataFormat(dataFormat.getFormat("#,##0"));

        CellStyle currencyStyle = workbook.createCellStyle();
        currencyStyle.cloneStyleFrom(textStyle);
        currencyStyle.setAlignment(HorizontalAlignment.RIGHT);
        currencyStyle.setDataFormat(dataFormat.getFormat("#,##0 \"₫\""));

        CellStyle percentStyle = workbook.createCellStyle();
        percentStyle.cloneStyleFrom(textStyle);
        percentStyle.setAlignment(HorizontalAlignment.RIGHT);
        percentStyle.setDataFormat(dataFormat.getFormat("0.0\"%\""));

        return new Styles(headerStyle, titleStyle, textStyle, intStyle, currencyStyle, percentStyle);
    }

    public static SXSSFSheet createSheetWithHeader(
            SXSSFWorkbook workbook,
            String sheetName,
            String[] headers,
            int[] columnWidthsChars,
            Styles styles
    ) {
        SXSSFSheet sheet = workbook.createSheet(sheetName);
        sheet.createFreezePane(0, 1);

        Row headerRow = sheet.createRow(0);
        headerRow.setHeightInPoints(24f);
        for (int i = 0; i < headers.length; i++) {
            Cell cell = headerRow.createCell(i, CellType.STRING);
            cell.setCellValue(headers[i]);
            cell.setCellStyle(styles.header());
            int widthChars = (columnWidthsChars != null && i < columnWidthsChars.length)
                    ? columnWidthsChars[i]
                    : 18;
            sheet.setColumnWidth(i, widthChars * 256);
        }
        return sheet;
    }

    public static void writeText(Row row, int col, String value, CellStyle style) {
        Cell cell = row.createCell(col, CellType.STRING);
        cell.setCellValue(SpreadsheetSanitizer.sanitize(value));
        if (style != null) {
            cell.setCellStyle(style);
        }
    }

    public static void writeNumber(Row row, int col, Number value, CellStyle style) {
        Cell cell = row.createCell(col, CellType.NUMERIC);
        cell.setCellValue(value != null ? value.doubleValue() : 0.0);
        if (style != null) {
            cell.setCellStyle(style);
        }
    }

    public static void writeCurrency(Row row, int col, BigDecimal value, CellStyle style) {
        Cell cell = row.createCell(col, CellType.NUMERIC);
        cell.setCellValue(value != null ? value.doubleValue() : 0.0);
        if (style != null) {
            cell.setCellStyle(style);
        }
    }

    public static void writeAndDispose(SXSSFWorkbook workbook, OutputStream out) throws IOException {
        try {
            workbook.write(out);
            out.flush();
        } finally {
            workbook.dispose();
            workbook.close();
        }
    }

    private static void applyThinBorders(CellStyle style, short colorIndex) {
        style.setBorderTop(BorderStyle.THIN);
        style.setBorderBottom(BorderStyle.THIN);
        style.setBorderLeft(BorderStyle.THIN);
        style.setBorderRight(BorderStyle.THIN);
        style.setTopBorderColor(colorIndex);
        style.setBottomBorderColor(colorIndex);
        style.setLeftBorderColor(colorIndex);
        style.setRightBorderColor(colorIndex);
    }

    public record Styles(
            CellStyle header,
            CellStyle title,
            CellStyle text,
            CellStyle integer,
            CellStyle currency,
            CellStyle percent
    ) {
    }
}
