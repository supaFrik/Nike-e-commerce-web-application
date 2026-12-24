package vn.demo.nike.features.catalog.category;

import org.flywaydb.core.api.FlywayException;
import org.flywaydb.core.api.MigrationVersion;
import org.flywaydb.core.api.callback.BaseCallback;
import org.flywaydb.core.api.callback.Context;
import org.flywaydb.core.api.callback.Event;
import org.springframework.stereotype.Component;

import java.sql.SQLException;

// V13 assumes these category IDs already exist. Keep applied migrations immutable.
@Component
public class SeedCatalogCategories extends BaseCallback {
    @Override
    public boolean supports(Event event, Context context) {
        return event == Event.BEFORE_EACH_MIGRATE
                && MigrationVersion.fromVersion("13").equals(context.getMigrationInfo().getVersion());
    }

    @Override
    public void handle(Event event, Context context) {
        try (var statement = context.getConnection().createStatement()) {
            statement.executeUpdate("""
                    INSERT INTO category (id, name, create_date, update_date)
                    SELECT seed.id, seed.name, NOW(6), NOW(6)
                    FROM (
                        SELECT 1 AS id, 'Men' AS name
                        UNION ALL SELECT 2, 'Women'
                        UNION ALL SELECT 3, 'Kids'
                        UNION ALL SELECT 4, 'Unisex'
                    ) seed
                    LEFT JOIN category existing ON existing.id = seed.id
                    WHERE existing.id IS NULL
                    """);
        } catch (SQLException e) {
            throw new FlywayException("Could not seed catalog categories before V13", e);
        }
    }
}
