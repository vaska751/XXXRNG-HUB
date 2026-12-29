package xxxrng.vizuals;

import com.google.gson.Gson;
import com.google.gson.GsonBuilder;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.List;
import net.fabricmc.loader.api.FabricLoader;

final class Config {
    private static final Gson GSON = new GsonBuilder().setPrettyPrinting().create();
    private static final Path FILE = FabricLoader.getInstance().getConfigDir().resolve("xxxrng-vizuals.json");

    boolean trail = true;
    boolean hitEffect = true;
    boolean hitCounter = true;
    boolean compass = true;
    boolean unitPrice = true;
    int particle = 0;
    List<Marker> markers = new ArrayList<>();

    record Marker(String name, String world, String dimension, double x, double z) {}

    static Config load() {
        if (Files.exists(FILE)) {
            try {
                Config c = GSON.fromJson(Files.readString(FILE), Config.class);
                if (c != null) {
                    if (c.markers == null) c.markers = new ArrayList<>();
                    return c;
                }
            } catch (IOException | RuntimeException e) {
                System.err.println("[xxxrng vizuals] Cannot read config: " + e);
            }
        }
        return new Config();
    }

    void save() {
        try {
            Files.writeString(FILE, GSON.toJson(this));
        } catch (IOException e) {
            System.err.println("[xxxrng vizuals] Cannot save config: " + e);
        }
    }
}
