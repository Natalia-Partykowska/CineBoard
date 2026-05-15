import { createApp } from "./app";
import { env, validateEnv } from "./config/env";

validateEnv();

const app = createApp();

app.listen(env.port, () => {
  console.log(`CineBoard backend listening on :${env.port}`);
});
