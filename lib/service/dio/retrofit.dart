import 'package:dio/dio.dart';
import 'package:manhuagui_flutter/service/dio/public_manga.dart';
import 'package:manhuagui_flutter/config.dart';
import 'package:manhuagui_flutter/model/author.dart';
import 'package:manhuagui_flutter/model/category.dart';
import 'package:manhuagui_flutter/model/chapter.dart';
import 'package:manhuagui_flutter/model/comment.dart';
import 'package:manhuagui_flutter/model/message.dart';
import 'package:manhuagui_flutter/model/order.dart';
import 'package:manhuagui_flutter/model/manga.dart';
import 'package:manhuagui_flutter/model/result.dart';
import 'package:retrofit/http.dart';
import 'package:retrofit/dio.dart';

part 'retrofit.g.dart';

@RestApi(baseUrl: BASE_API_URL)
abstract class RestClient {
  factory RestClient(Dio dio, {String baseUrl}) = _RestClient;

  @GET('/')
  Future<HttpResponse<dynamic>> ping();

  @GET('/manga')
  Future<Result<ResultPage<TinyManga>>> getAllMangas({@Query('page') required int page, @Query('order') required MangaOrder order, @Query('allow_cache') bool allowCache = false});

  @GET('/manga/{mid}')
  Future<Result<Manga>> getApiManga({@Path() required int mid, @Query('allow_cache') bool allowCache = false});

  @GET('https://www.manhuagui.com/comic/{mid}/')
  Future<String> getPublicMangaPage({@Path() required int mid});

  @GET('/manga/{mid}/{cid}')
  Future<Result<MangaChapter>> getMangaChapter({@Path() required int mid, @Path() required int cid, @Query('allow_cache') bool allowCache = false});

  @GET('/manga/random')
  Future<Result<RandomMangaInfo>> getRandomManga({@Query('allow_cache') bool allowCache = false});

  @GET('/list/serial')
  Future<Result<MangaGroupList>> getHotSerialMangas({@Query('allow_cache') bool allowCache = false});

  @GET('/list/finish')
  Future<Result<MangaGroupList>> getFinishedMangas({@Query('allow_cache') bool allowCache = false});

  @GET('/list/latest')
  Future<Result<MangaGroupList>> getLatestMangas({@Query('allow_cache') bool allowCache = false});

  @GET('/list/homepage')
  Future<Result<HomepageMangaGroupList>> getHomepageMangas({@Query('allow_cache') bool allowCache = false});

  @GET('/list/updated')
  Future<Result<ResultPage<TinyManga>>> getRecentUpdatedMangas({@Query('page') required int page, @Query('limit') int limit = 42, @Query('allow_cache') bool allowCache = false});

  @GET('/category')
  Future<Result<CategoryList>> getCategories({@Query('allow_cache') bool allowCache = false});

  @GET('/category/genre')
  Future<Result<ResultPage<Category>>> getGenres({@Query('allow_cache') bool allowCache = false});

  @GET('/category/zones')
  Future<Result<ResultPage<Category>>> getZones({@Query('allow_cache') bool allowCache = false});

  @GET('/category/ages')
  Future<Result<ResultPage<Category>>> getAges({@Query('allow_cache') bool allowCache = false});

  @GET('/category/genre/{genre}')
  Future<Result<ResultPage<TinyManga>>> getGenreMangas({@Path() required String genre, @Query('zone') required String zone, @Query('age') required String age, @Query('status') required String status, @Query('page') required int page, @Query('order') required MangaOrder order, @Query('allow_cache') bool allowCache = false});

  @GET('/search')
  Future<Result<ResultPage<SmallManga>>> searchMangas({@Query('keyword') required String keyword, @Query('page') required int page, @Query('order') required MangaOrder order, @Query('allow_cache') bool allowCache = false});

  @GET('/author')
  Future<Result<ResultPage<SmallAuthor>>> getAllAuthors({@Query('genre') required String genre, @Query('zone') required String zone, @Query('age') required String age, @Query('page') required int page, @Query('order') required AuthorOrder order, @Query('allow_cache') bool allowCache = false});

  @GET('/author/{aid}')
  Future<Result<Author>> getAuthor({@Path() required int aid, @Query('allow_cache') bool allowCache = false});

  @GET('/author/{aid}/manga')
  Future<Result<ResultPage<SmallManga>>> getAuthorMangas({@Path() required int aid, @Query('page') required int page, @Query('order') required MangaOrder order, @Query('allow_cache') bool allowCache = false});

  @GET('/rank/day')
  Future<Result<ResultPage<MangaRanking>>> getDayRanking({@Query('type') required String type, @Query('allow_cache') bool allowCache = false});

  @GET('/rank/week')
  Future<Result<ResultPage<MangaRanking>>> getWeekRanking({@Query('type') required String type, @Query('allow_cache') bool allowCache = false});

  @GET('/rank/month')
  Future<Result<ResultPage<MangaRanking>>> getMonthRanking({@Query('type') required String type, @Query('allow_cache') bool allowCache = false});

  @GET('/rank/total')
  Future<Result<ResultPage<MangaRanking>>> getTotalRanking({@Query('type') required String type, @Query('allow_cache') bool allowCache = false});

  @GET('/comment/manga/{mid}')
  Future<Result<ResultPage<Comment>>> getMangaComments({@Path() required int mid, @Query('page') required int page, @Query('allow_cache') bool allowCache = false});

  @POST('/comment/{cid}/like')
  Future<Result> likeComment({@Path() required int cid});

  @GET('/message')
  Future<Result<ResultPage<Message>>> getMessages({@Query('allow_cache') bool allowCache = false});

  @GET('/message/latest')
  Future<Result<LatestMessage>> getLatestMessage({@Query('allow_cache') bool allowCache = false});
}

extension MangaDetails on RestClient {
  Future<Result<Manga>> getManga({required int mid, bool allowCache = false}) async {
    Manga? metadata;
    try {
      final result = await getApiManga(mid: mid, allowCache: allowCache);
      metadata = result.data;
      if (!metadata.copyright || (metadata.title.isNotEmpty && metadata.chapterGroups.any((g) => g.chapters.isNotEmpty))) {
        return result;
      }
    } on TypeError {
      // Incomplete metadata can also be missing a required JSON field.
    } on DioError catch (e) {
      if (e.response?.statusCode == 403 || e.response?.statusCode == 401) rethrow;
      // The public series page also works when the metadata service is offline.
    }
    final source = await getPublicMangaPage(mid: mid);
    final manga = parsePublicManga(source, mid, api: metadata);
    return Result(code: 200, message: 'success', data: manga);
  }
}
