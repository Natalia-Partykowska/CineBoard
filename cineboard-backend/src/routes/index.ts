import type { NextFunction, Request, Response } from "express";
import { Router } from "express";
import { genresRouter, mapGenreRouteError } from "./genres";
import { healthRouter } from "./health";
import { mapMovieRouteError, moviesRouter } from "./movies";

export const apiRouter = Router();

apiRouter.use(healthRouter);
apiRouter.use("/movies", moviesRouter);
apiRouter.use("/genres", genresRouter);
apiRouter.use((error: unknown, _req: Request, _res: Response, next: NextFunction) => {
  try {
    mapMovieRouteError(error);
  } catch (mappedError) {
    next(mappedError);
    return;
  }
});
apiRouter.use((error: unknown, _req: Request, _res: Response, next: NextFunction) => {
  try {
    mapGenreRouteError(error);
  } catch (mappedError) {
    next(mappedError);
    return;
  }
});
